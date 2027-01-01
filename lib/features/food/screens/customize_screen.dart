import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/money/money.dart';
import 'package:customer_app/core/responsive/responsive.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/menu_item.dart';
import 'package:customer_app/shared/widgets/app_button.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/app_snack_bar.dart';
import 'package:customer_app/shared/widgets/error_state.dart';
import 'package:customer_app/shared/widgets/food_image.dart';
import 'package:customer_app/shared/widgets/route_loading.dart';
import 'package:customer_app/state/providers.dart';

class CustomizeRoute extends ConsumerStatefulWidget {
  final String itemId;
  final String initialSpice;
  final String initialStyle;
  const CustomizeRoute({
    required this.itemId,
    this.initialSpice = 'Medium',
    this.initialStyle = 'Steamed',
    super.key,
  });
  @override
  ConsumerState<CustomizeRoute> createState() => _CustomizeRouteState();
}

class _CustomizeRouteState extends ConsumerState<CustomizeRoute> {
  MenuItem? _item;
  bool _loading = true;
  String? _error;
  String _selectedSize = '8 Pcs';
  String? _selectedVariantId;
  late String _spice;
  late String _servingStyle;
  final Set<String> _extras = {'Extra Schezwan Chutney', 'Extra Green Chutney'};
  final Map<String, Set<String>> _selectedModifierIdsByGroup = {};

  static const _spices = ['Mild', 'Medium', 'Spicy'];
  static const Map<String, int> _extraPrices = {
    'Extra Momos (4 Pcs)': 40,
    'Extra Schezwan Chutney': 15,
    'Extra Mayonnaise': 15,
    'Extra Green Chutney': 15,
  };

  @override
  void initState() {
    super.initState();
    _spice = widget.initialSpice;
    _servingStyle = widget.initialStyle;
    _load();
  }

  Future<void> _load() async {
    try {
      final item = await ref.read(catalogRepositoryProvider).getItem(widget.itemId);
      if (!mounted) return;
      if (item != null && item.variants.isNotEmpty) {
        _selectedVariantId = item.variants.first.id;
        _selectedSize = item.variants.first.name;
      }
      if (item != null && item.modifierGroups.isNotEmpty) {
        for (final g in item.modifierGroups) {
          _selectedModifierIdsByGroup[g.id] = <String>{};
          if (g.isRequired && g.modifiers.isNotEmpty) {
            final takeCount = g.minSelect > 0 ? g.minSelect : 1;
            for (var i = 0; i < takeCount && i < g.modifiers.length; i++) {
              _selectedModifierIdsByGroup[g.id]!.add(g.modifiers[i].id);
            }
          }
        }
      }
      setState(() {
        _item = item;
        _loading = false;
      });
      if (item == null) {
        setState(() => _error = AppStrings.unavailableOrNoLongerExists);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.unableToLoadMenu;
        _loading = false;
      });
    }
  }

  List<(String, int)> _portionOptions(MenuItem item) {
    final base = item.price;
    return [
      ('4 Pcs', (base - 30).clamp(30, base)),
      ('8 Pcs', base),
      ('12 Pcs', base + 30),
    ];
  }

  ApiMenuVariantDto? get _activeApiVariant {
    final item = _item;
    if (item == null || item.variants.isEmpty) return null;
    return item.variants.where((v) => v.id == _selectedVariantId).firstOrNull ??
        item.variants.first;
  }

  List<ApiMenuModifierDto> get _selectedApiModifiers {
    final item = _item;
    if (item == null || item.modifierGroups.isEmpty) return const [];
    final selectedIds = _selectedModifierIdsByGroup.values
        .expand((s) => s)
        .toSet();
    final list = <ApiMenuModifierDto>[];
    for (final g in item.modifierGroups) {
      for (final m in g.modifiers) {
        if (selectedIds.contains(m.id)) list.add(m);
      }
    }
    return list;
  }

  int _totalRupees() {
    final item = _item;
    if (item == null) return 0;

    if (item.variants.isNotEmpty || item.modifierGroups.isNotEmpty) {
      final base = _activeApiVariant?.price ?? item.price.toDouble();
      final mods = _selectedApiModifiers.fold<double>(
        0,
        (sum, m) => sum + m.priceDelta,
      );
      return (base + mods).round();
    }

    final portionPrice =
        _portionOptions(item).firstWhere((p) => p.$1 == _selectedSize).$2;
    final extrasPrice =
        _extras.fold(0, (sum, e) => sum + (_extraPrices[e] ?? 0));
    return portionPrice + extrasPrice;
  }

  void _toggleApiModifier(ApiMenuModifierGroupDto group, ApiMenuModifierDto mod) {
    final set = _selectedModifierIdsByGroup.putIfAbsent(group.id, () => <String>{});
    setState(() {
      if (set.contains(mod.id)) {
        if (set.length > group.minSelect) {
          set.remove(mod.id);
        } else {
          showAppSnackBar(
            context,
            message: 'Select at least ${group.minSelect} option(s) for ${group.name}',
          );
        }
      } else {
        if (group.maxSelect <= 1) {
          set
            ..clear()
            ..add(mod.id);
        } else if (set.length < group.maxSelect) {
          set.add(mod.id);
        } else {
          showAppSnackBar(
            context,
            message: 'Maximum ${group.maxSelect} option(s) allowed for ${group.name}',
          );
        }
      }
    });
  }

  void _addToCart() {
    final item = _item;
    if (item == null) return;

    for (final g in item.modifierGroups) {
      final count = _selectedModifierIdsByGroup[g.id]?.length ?? 0;
      final minRequired = g.isRequired ? (g.minSelect > 0 ? g.minSelect : 1) : g.minSelect;
      if (count < minRequired) {
        showAppSnackBar(
          context,
          message: 'Please select at least $minRequired option(s) in ${g.name}',
        );
        return;
      }
    }

    final unitPrice = _totalRupees();
    final hasApiOptions = item.variants.isNotEmpty || item.modifierGroups.isNotEmpty;
    final apiMods = _selectedApiModifiers;
    final sizeLabel = _activeApiVariant?.name ?? _selectedSize;

    ref.read(appStateProvider.notifier).addCartItems([
      CartItem(
        food: item,
        quantity: 1,
        size: sizeLabel,
        spice: _spice,
        servingStyle: _servingStyle,
        extras: hasApiOptions
            ? apiMods.map((m) => m.name).toList(growable: false)
            : _extras.toList(),
        unitPrice: unitPrice,
        variantId: _activeApiVariant?.id,
        modifierIds: hasApiOptions
            ? apiMods.map((m) => m.id).toList(growable: false)
            : const [],
      ),
    ]);
    if (mounted) {
      context.push(
        '/added-to-cart?name=${Uri.encodeComponent(item.name)}&size=${Uri.encodeComponent(sizeLabel)}&price=$unitPrice',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const RouteLoading(child: DetailSkeleton());
    if (_error != null || _item == null) {
      return AppScaffold(
        title: AppStrings.customizeYourOrder,
        showBack: true,
        child: ErrorState(
          message: _error ?? AppStrings.unavailableOrNoLongerExists,
          onRetry: _load,
        ),
      );
    }

    final item = _item!;
    final hasApiVariants = item.variants.isNotEmpty;
    final hasApiModifiers = item.modifierGroups.isNotEmpty;
    final portions = _portionOptions(item);
    final total = _totalRupees();

    return AppScaffold(
      title: AppStrings.customizeYourOrder,
      showBack: true,
      stickyFooter: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppStrings.total,
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                Text(
                  Money.rupees(total).format(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: AppButton(text: AppStrings.addToCart, onPressed: _addToCart),
            ),
          ],
        ),
      ),
      child: ContentFrame(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    FoodImage(
                      url: item.image,
                      width: 56,
                      height: 56,
                      borderRadius: AppRadius.sm,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.priceMoney.format(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                AppStrings.chooseQuantity,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              if (hasApiVariants)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: item.variants.map((v) {
                    final selected = _selectedVariantId == v.id;
                    return InkWell(
                      onTap: () => setState(() {
                        _selectedVariantId = v.id;
                        _selectedSize = v.name;
                      }),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.background,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: selected ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              v.name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: selected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '₹${v.price.round()}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white.withValues(alpha: 0.9)
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                )
              else
                Row(
                  children: portions.map((p) {
                    final selected = _selectedSize == p.$1;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: p.$1 == portions.last.$1 ? 0 : 10,
                        ),
                        child: InkWell(
                          onTap: () => setState(() => _selectedSize = p.$1),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  p.$1,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '₹${p.$2}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? Colors.white.withValues(alpha: 0.9)
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 22),
              const Text(
                AppStrings.spiceLevel,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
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
                            color: selected ? AppColors.primary : AppColors.background,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: selected ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            s,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              if (hasApiModifiers)
                ...item.modifierGroups.map((g) {
                  final selectedSet = _selectedModifierIdsByGroup[g.id] ?? const {};
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              g.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (g.isRequired) ...[
                              const SizedBox(width: 8),
                              const Text(
                                'Required',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...g.modifiers.map((m) {
                          final checked = selectedSet.contains(m.id);
                          return InkWell(
                            onTap: () => _toggleApiModifier(g, m),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: [
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: checked
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        color: checked
                                            ? AppColors.primary
                                            : AppColors.border,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: checked
                                        ? const Icon(
                                            Icons.check,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      m.name,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (m.priceDelta != 0)
                                    Text(
                                      '+₹${m.priceDelta.round()}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                })
              else ...[
                const Text(
                  AppStrings.addExtras,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ..._extraPrices.entries.map((e) {
                  final checked = _extras.contains(e.key);
                  return InkWell(
                    onTap: () => setState(() {
                      if (checked) {
                        _extras.remove(e.key);
                      } else {
                        _extras.add(e.key);
                      }
                    }),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: checked
                                  ? AppColors.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: checked
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: 1.5,
                              ),
                            ),
                            child: checked
                                ? const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              e.key,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '₹${e.value}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
