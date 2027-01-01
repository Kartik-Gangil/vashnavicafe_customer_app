import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/food_image.dart';
import '../../../shared/widgets/route_loading.dart';
import '../../../state/providers.dart';
import 'package:customer_app/data/models/menu_item.dart';

class MenuItemRoute extends ConsumerStatefulWidget {
  final String itemId;
  const MenuItemRoute({required this.itemId, super.key});
  @override
  ConsumerState<MenuItemRoute> createState() => _MenuItemRouteState();
}

class _MenuItemRouteState extends ConsumerState<MenuItemRoute> {
  MenuItem? _item;
  bool _loading = true;
  String? _error;
  String _spice = 'Mild';
  String _servingStyle = 'Steamed';

  static const _spices = ['Mild', 'Medium', 'Spicy'];
  static const _styles = ['Steamed', 'Fried', 'Tandoori'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final item = await ref.read(catalogRepositoryProvider).getItem(widget.itemId);
      if (!mounted) return;
      setState(() {
        _item = item;
        _loading = false;
      });
      if (item == null) setState(() => _error = AppStrings.unavailableOrNoLongerExists);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.unableToLoadMenu;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const RouteLoading(child: DetailSkeleton());
    if (_error != null || _item == null) {
      return AppScaffold(
        title: 'Menu',
        showBack: true,
        child: ErrorState(message: _error ?? AppStrings.unavailableOrNoLongerExists, onRetry: _load),
      );
    }

    final item = _item!;
    final isFav = ref.watch(appStateProvider).favoriteIds.contains(item.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: const Border(top: BorderSide(color: AppColors.border)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Price', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  Text(
                    item.priceMoney.format(),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: AppButton(
                  text: 'Customize  →',
                  onPressed: () => context.push(
                    '${Paths.menuItemCustomizePath(item.id)}?spice=$_spice&style=$_servingStyle',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: ContentFrame(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _CircleAction(
                      icon: Icons.chevron_left_rounded,
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(Paths.home);
                        }
                      },
                    ),
                    const Spacer(),
                    _CircleAction(
                      icon: Icons.share_outlined,
                      onTap: () => showAppSnackBar(context, message: 'Link copied for ${item.name}'),
                    ),
                    const SizedBox(width: 10),
                    _CircleAction(
                      icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      iconColor: isFav ? AppColors.danger : AppColors.textPrimary,
                      onTap: () => ref.read(appStateProvider.notifier).toggleFavorite(item.id),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Stack(
                  children: [
                    FoodImage(
                      url: item.image,
                      height: 220,
                      width: double.infinity,
                      borderRadius: AppRadius.lg,
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.success, width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: const Text(
                          '1 / 4',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  item.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  item.priceMoney.format(),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.warning, size: 18),
                    const SizedBox(width: 4),
                    Text('${item.rating}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 4),
                    Text('(${item.reviews})', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(width: 12),
                    const Text('|', style: TextStyle(color: AppColors.border)),
                    const SizedBox(width: 12),
                    const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    const Text('15-20 mins', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Soft and juicy ${item.name.toLowerCase()} prepared fresh to order and served hot with our signature house chutney.',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Customize Spice Level',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 10),
                Row(
                  children: _spices.map((s) {
                    final selected = _spice == s;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: s == _spices.last ? 0 : 10),
                        child: InkWell(
                          onTap: () => setState(() => _spice = s),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: selected ? AppColors.primaryTint : AppColors.background,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              s,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selected ? AppColors.primary : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Serving Style',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 10),
                Row(
                  children: _styles.map((s) {
                    final selected = _servingStyle == s;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: s == _styles.last ? 0 : 10),
                        child: InkWell(
                          onTap: () => setState(() => _servingStyle = s),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: selected ? AppColors.primaryTint : AppColors.background,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              s,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selected ? AppColors.primary : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                const Text(
                  'About',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _AboutItem(icon: Icons.dining_outlined, label: '8 Pcs'),
                    _AboutItem(icon: Icons.local_fire_department_outlined, label: '350 kcal'),
                    _AboutItem(icon: Icons.bolt_rounded, label: 'Protein Rich'),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.icon, required this.onTap, this.iconColor});
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 20, color: iconColor ?? AppColors.textPrimary),
      ),
    );
  }
}

class _AboutItem extends StatelessWidget {
  const _AboutItem({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: AppColors.textSecondary),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
      ],
    );
  }
}
