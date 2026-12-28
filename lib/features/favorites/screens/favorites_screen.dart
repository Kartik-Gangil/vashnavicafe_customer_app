import 'package:flutter/material.dart';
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
import 'package:customer_app/data/models/menu_item.dart';

class FavoritesRoute extends ConsumerStatefulWidget {
  const FavoritesRoute({super.key});
  @override
  ConsumerState<FavoritesRoute> createState() => _FavoritesRouteState();
}

class _FavoritesRouteState extends ConsumerState<FavoritesRoute> {
  List<MenuItem> _menuItems = [];
  bool _loading = true;
  bool _editMode = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = await ref.read(catalogRepositoryProvider).getCatalog();
    if (!mounted) return;
    setState(() {
      _menuItems = catalog.menuItems;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final favoriteIds = ref.watch(appStateProvider).favoriteIds;
    final favorites = _menuItems.where((item) => favoriteIds.contains(item.id)).toList();

    return AppScaffold(
      title: AppStrings.favorites,
      showBack: true,
      rightLabel: favorites.isEmpty ? null : (_editMode ? 'Done' : 'Edit'),
      onRightTap: () => setState(() => _editMode = !_editMode),
      child: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : favorites.isEmpty
              ? EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: AppStrings.yourFavoriteItems,
                  message: 'You haven’t favorited any items yet.',
                  actionLabel: AppStrings.exploreMenu,
                  action: () => context.go(Paths.home),
                )
              : ContentFrame(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: favorites.length,
                    itemBuilder: (_, i) {
                      final item = favorites[i];
                      return FoodListCard(
                        item: item,
                        favorite: true,
                        showReviewsCount: false,
                        onFavorite: () {
                          ref.read(appStateProvider.notifier).toggleFavorite(item.id);
                          showAppSnackBar(context, message: '${item.name} removed from favorites');
                        },
                        onTap: () => context.push(Paths.menuItemPath(item.id)),
                      );
                    },
                  ),
                ),
    );
  }
}
