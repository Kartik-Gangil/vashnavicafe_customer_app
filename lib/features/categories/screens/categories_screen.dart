import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/app_scaffold.dart';
import 'package:customer_app/data/models/category.dart';
import '../../../state/providers.dart';

class CategoriesRoute extends ConsumerStatefulWidget {
  const CategoriesRoute({super.key});
  @override
  ConsumerState<CategoriesRoute> createState() => _CategoriesRouteState();
}

class _CategoriesRouteState extends ConsumerState<CategoriesRoute> {
  List<Category> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = await ref.read(catalogRepositoryProvider).getCatalog();
    if (!mounted) return;
    setState(() {
      _categories = catalog.categories;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: AppStrings.categories,
      showBack: true,
      child: _loading
          ? const ContentFrame(child: CategoryGridSkeleton())
          : ContentFrame(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 22,
                  childAspectRatio: 0.78,
                ),
                itemCount: _categories.length,
                itemBuilder: (_, i) {
                  final cat = _categories[i];
                  return InkWell(
                    onTap: () => context.push(Paths.categoryListingPath(cat.id)),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          alignment: Alignment.center,
                          child: Text(cat.emoji, style: const TextStyle(fontSize: 34)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cat.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${cat.itemCount} Items',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
