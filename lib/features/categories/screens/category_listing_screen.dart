import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/food_card.dart';
import '../../../state/providers.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/menu_item.dart';

class CategoryListingRoute extends ConsumerStatefulWidget {
  final String categoryId;
  const CategoryListingRoute({required this.categoryId, super.key});
  @override
  ConsumerState<CategoryListingRoute> createState() => _CategoryListingRouteState();
}

class _CategoryListingRouteState extends ConsumerState<CategoryListingRoute> {
  List<MenuItem> _menuItems = [];
  String _categoryName = '';
  String _selectedFilter = 'All';
  bool _loading = true;

  static const _momoFilters = ['All', 'Veg', 'Paneer', 'Soyabean', 'Fried'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = await ref.read(catalogRepositoryProvider).getCatalog();
    if (!mounted) return;
    final category = catalog.categories.where((c) => c.id == widget.categoryId).firstOrNull;
    final name = category?.name ?? widget.categoryId;
    final items = catalog.menuItems.where((item) => item.category.toLowerCase() == name.toLowerCase()).toList();
    setState(() {
      _categoryName = name;
      _menuItems = items.isNotEmpty ? items : catalog.menuItems;
      _loading = false;
    });
  }

  List<MenuItem> get _filteredItems {
    if (_selectedFilter == 'All') return _menuItems;
    final q = _selectedFilter.toLowerCase();
    return _menuItems
        .where((i) => i.name.toLowerCase().contains(q) || i.description.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filters = widget.categoryId == 'momos'
        ? _momoFilters
        : const ['All', 'Steamed', 'Special', 'Chilled'];
    final items = _filteredItems;

    return AppScaffold(
      title: _categoryName.isEmpty ? AppStrings.categories : _categoryName,
      showBack: true,
      child: _loading
          ? const ContentFrame(child: ListSkeleton(itemCount: 6))
          : ContentFrame(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Row(
                      children: filters.map((f) {
                        final active = _selectedFilter == f;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setState(() => _selectedFilter = f),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                              decoration: BoxDecoration(
                                color: active ? AppColors.primary : AppColors.background,
                                borderRadius: BorderRadius.circular(AppRadius.full),
                                border: Border.all(color: active ? AppColors.primary : AppColors.border),
                              ),
                              child: Text(
                                f,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: active ? Colors.white : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  Expanded(
                    child: items.isEmpty
                        ? const EmptyState(
                            icon: Icons.restaurant_menu,
                            title: 'No items',
                            message: 'No items match this filter.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: items.length,
                            itemBuilder: (_, i) {
                              final item = items[i];
                              return FoodListCard(
                                item: item,
                                onTap: () => context.push(Paths.menuItemPath(item.id)),
                                onAdd: () {
                                  ref.read(appStateProvider.notifier).addCartItems([
                                    CartItem(food: item, quantity: 1, size: '8 Pcs', spice: 'Mild', extras: const []),
                                  ]);
                                  showAppSnackBar(context, message: '${item.name} added to cart');
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
