import 'dart:async';
import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/food_card.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../state/providers.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/menu_item.dart';

class SearchRoute extends ConsumerStatefulWidget {
  final String q;
  const SearchRoute({required this.q, super.key});
  @override
  ConsumerState<SearchRoute> createState() => _SearchRouteState();
}

class _SearchRouteState extends ConsumerState<SearchRoute> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String _selectedFilter = 'All';
  List<MenuItem> _results = [];
  bool _loading = false;
  bool _searched = false;

  static const _trending = [
    'Veg Momos',
    'Paneer Cheela',
    'Pav Bhaji',
    'Schezwan Momos',
    'Manchurian',
  ];

  static const _filterTabs = ['All', 'Momos', 'Cheela', 'Drinks'];

  @override
  void initState() {
    super.initState();
    _query = widget.q;
    _controller.text = widget.q;
    if (widget.q.isNotEmpty) _performSearch(widget.q);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    setState(() => _query = value);
    if (value.trim().length < 2) {
      setState(() {
        _results = [];
        _searched = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), () => _performSearch(value));
  }

  void _runInstantSearch(String text) {
    _controller.text = text;
    _controller.selection = TextSelection.fromPosition(TextPosition(offset: text.length));
    setState(() => _query = text);
    _performSearch(text);
  }

  Future<void> _performSearch(String value) async {
    final q = value.trim();
    if (q.length < 2) {
      setState(() {
        _results = [];
        _loading = false;
        _searched = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _searched = true;
    });
    ref.read(appStateProvider.notifier).addSearchQuery(q);
    try {
      final results = await ref.read(catalogRepositoryProvider).searchItems(q);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _addToCart(MenuItem item) {
    ref.read(appStateProvider.notifier).addCartItems([
      CartItem(food: item, quantity: 1, size: '8 Pcs', spice: 'Mild', extras: const []),
    ]);
    showAppSnackBar(context, message: '${item.name} added to cart');
  }

  List<MenuItem> get _filteredResults {
    if (_selectedFilter == 'All') return _results;
    return _results.where((item) => item.category.toLowerCase() == _selectedFilter.toLowerCase()).toList();
  }

  @override
  Widget build(BuildContext context) {
    final recent = ref.watch(appStateProvider).recentSearches;
    final showResults = _searched && _query.trim().length >= 2;
    final filtered = _filteredResults;

    return AppScaffold(
      title: showResults ? 'Search Results' : AppStrings.search,
      rightAction: IconButton(
        icon: const Icon(Icons.mic_none_rounded, size: 22, color: AppColors.textPrimary),
        onPressed: () => showAppSnackBar(context, message: 'Voice search coming soon'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onChanged: _onChanged,
                      onSubmitted: _performSearch,
                      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Search for food, dishes...',
                        hintStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    InkWell(
                      onTap: () {
                        _controller.clear();
                        _onChanged('');
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                      ),
                    ),
                  const SizedBox(width: 4),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(Icons.tune_rounded, size: 17, color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: !showResults
                ? SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (recent.isNotEmpty) ...[
                          Row(
                            children: [
                              const Text(
                                'Recent Searches',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () => ref.read(appStateProvider.notifier).clearRecentSearches(),
                                child: const Text(
                                  'Clear All',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                                ),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: recent
                                .map((tag) => InkWell(
                                      onTap: () => _runInstantSearch(tag),
                                      borderRadius: BorderRadius.circular(AppRadius.full),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(AppRadius.full),
                                          border: Border.all(color: AppColors.border),
                                        ),
                                        child: Text(
                                          tag,
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 24),
                        ],
                        const Text(
                          'Trending Searches',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        ..._trending.map((item) => Column(
                              children: [
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    item,
                                    style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                                  ),
                                  trailing: const Icon(Icons.north_east_rounded, size: 18, color: AppColors.textSecondary),
                                  onTap: () => _runInstantSearch(item),
                                ),
                                const Divider(height: 1, color: AppColors.border),
                              ],
                            )),
                      ],
                    ),
                  )
                : _loading
                    ? const ListSkeleton(itemCount: 5)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'Results for "${_query.trim()}"',
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: _filterTabs.map((tab) {
                                final active = _selectedFilter == tab;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: InkWell(
                                    onTap: () => setState(() => _selectedFilter = tab),
                                    borderRadius: BorderRadius.circular(AppRadius.full),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                                      decoration: BoxDecoration(
                                        color: active ? AppColors.primary : AppColors.background,
                                        borderRadius: BorderRadius.circular(AppRadius.full),
                                        border: Border.all(color: active ? AppColors.primary : AppColors.border),
                                      ),
                                      child: Text(
                                        tab,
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
                          const SizedBox(height: 12),
                          Expanded(
                            child: filtered.isEmpty
                                ? EmptyState(
                                    icon: Icons.search_off_rounded,
                                    title: 'No results',
                                    message: 'No items match "$_query"',
                                    actionLabel: AppStrings.exploreMenu,
                                    action: () => context.go(Paths.home),
                                  )
                                : ListView.builder(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    itemCount: filtered.length,
                                    itemBuilder: (_, i) {
                                      final item = filtered[i];
                                      return FoodListCard(
                                        item: item,
                                        onTap: () => context.push(Paths.menuItemPath(item.id)),
                                        onAdd: () => _addToCart(item),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}
