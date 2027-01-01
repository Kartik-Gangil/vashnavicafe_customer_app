import 'package:flutter/material.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/responsive/responsive.dart';
import 'package:customer_app/core/routing/route_paths.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/delivery_address.dart';
import 'package:customer_app/shared/widgets/app_button.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/app_snack_bar.dart';
import 'package:customer_app/shared/widgets/confirm_dialog.dart';
import 'package:customer_app/shared/widgets/empty_state.dart';
import 'package:customer_app/shared/widgets/error_state.dart';
import 'package:customer_app/state/providers.dart';

class CheckoutAddressRoute extends ConsumerStatefulWidget {
  const CheckoutAddressRoute({super.key});
  @override
  ConsumerState<CheckoutAddressRoute> createState() =>
      _CheckoutAddressRouteState();
}

class _CheckoutAddressRouteState extends ConsumerState<CheckoutAddressRoute> {
  String _selectedId = 'home';
  bool _loading = true;
  String? _error;
  List<DeliveryAddress> _addresses = [];

  @override
  void initState() {
    super.initState();
    _selectedId = ref.read(appStateProvider).selectedAddressId;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final addresses =
          await ref.read(addressRepositoryProvider).getAddresses();
      if (!mounted) return;
      ref.read(appStateProvider.notifier).setAddresses(addresses);
      setState(() {
        _addresses = addresses;
        if (addresses.isNotEmpty &&
            !addresses.any((a) => a.id == _selectedId)) {
          final def = addresses.where((a) => a.isDefault).firstOrNull;
          _selectedId = (def ?? addresses.first).id;
        }
        _loading = false;
      });
    } on CustomerApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.displayMessage;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.somethingWentWrong;
        _loading = false;
      });
    }
  }

  void _select(String id) {
    setState(() => _selectedId = id);
    ref.read(appStateProvider.notifier).setSelectedAddressId(id);
  }

  Future<void> _setDefault(DeliveryAddress address) async {
    try {
      await ref.read(addressRepositoryProvider).updateAddress(
            address.id,
            const UpdateAddressRequest(isDefault: true),
          );
      if (!mounted) return;
      _select(address.id);
      await _load();
      if (mounted) {
        showAppSnackBar(context, message: '${address.label} set as default');
      }
    } on CustomerApiException catch (e) {
      if (mounted) showAppSnackBar(context, message: e.displayMessage);
    } catch (_) {
      if (mounted) {
        showAppSnackBar(context, message: AppStrings.somethingWentWrong);
      }
    }
  }

  Future<void> _delete(DeliveryAddress address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Delete Address',
        message: 'Remove "${address.label}" from your saved addresses?',
        destructive: true,
        onConfirm: () => Navigator.of(context).pop(true),
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(addressRepositoryProvider).deleteAddress(address.id);
      if (!mounted) return;
      showAppSnackBar(context, message: 'Address deleted');
      await _load();
    } on CustomerApiException catch (e) {
      if (mounted) showAppSnackBar(context, message: e.displayMessage);
    } catch (_) {
      if (mounted) {
        showAppSnackBar(context, message: AppStrings.somethingWentWrong);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: AppStrings.selectAddress,
      showBack: true,
      stickyFooter: _addresses.isEmpty || _error != null
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: AppButton(
                text: AppStrings.deliverToThisAddress,
                onPressed: () {
                  ref
                      .read(appStateProvider.notifier)
                      .setSelectedAddressId(_selectedId);
                  context.push('${Paths.checkoutPayment}?addressId=$_selectedId');
                },
              ),
            ),
      child: _loading
          ? const ContentFrame(child: ListSkeleton(itemCount: 4, imageSize: 44))
          : _error != null
              ? ErrorState(message: _error!, onRetry: _load)
              : ContentFrame(
                  child: _addresses.isEmpty
                      ? EmptyState(
                          icon: Icons.location_off_rounded,
                          title: 'No addresses',
                          message: 'Add a delivery address to continue.',
                          actionLabel: AppStrings.addAddress,
                          action: () async {
                            await context.push(Paths.checkoutAddressNew);
                            if (mounted) await _load();
                          },
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _load,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () async {
                                      await context
                                          .push(Paths.checkoutAddressNew);
                                      if (mounted) await _load();
                                    },
                                    child: const Text(
                                      AppStrings.addNew,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                ..._addresses.map((a) {
                                  final selected = _selectedId == a.id;
                                  return InkWell(
                                    onTap: () => _select(a.id),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                    child: Container(
                                      margin:
                                          const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppColors.primaryTint
                                                .withValues(alpha: 0.45)
                                            : AppColors.background,
                                        border: Border.all(
                                          color: selected
                                              ? AppColors.primary
                                              : AppColors.border,
                                          width: selected ? 1.5 : 1,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.md,
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            margin:
                                                const EdgeInsets.only(top: 2),
                                            width: 20,
                                            height: 20,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: selected
                                                    ? AppColors.primary
                                                    : AppColors.border,
                                                width: 1.8,
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            child: selected
                                                ? Container(
                                                    width: 10,
                                                    height: 10,
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: AppColors.primary,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                      a.id == 'pg'
                                                          ? 'PG'
                                                          : a.label,
                                                      style: const TextStyle(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: AppColors
                                                            .textPrimary,
                                                      ),
                                                    ),
                                                    if (a.isDefault) ...[
                                                      const SizedBox(width: 8),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: AppColors
                                                              .primaryTint,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(4),
                                                        ),
                                                        child: const Text(
                                                          'Default',
                                                          style: TextStyle(
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: AppColors
                                                                .primary,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  a.address,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    color:
                                                        AppColors.textSecondary,
                                                    height: 1.4,
                                                  ),
                                                ),
                                                if (a.name.isNotEmpty ||
                                                    a.phone.isNotEmpty) ...[
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    [
                                                      if (a.name.isNotEmpty)
                                                        a.name,
                                                      if (a.phone.isNotEmpty)
                                                        a.phone,
                                                    ].join('  |  '),
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          PopupMenuButton<String>(
                                            icon: const Icon(
                                              Icons.more_vert_rounded,
                                              size: 18,
                                              color: AppColors.textSecondary,
                                            ),
                                            onSelected: (val) {
                                              if (val == 'default') {
                                                _setDefault(a);
                                              } else if (val == 'delete') {
                                                _delete(a);
                                              }
                                            },
                                            itemBuilder: (_) => [
                                              if (!a.isDefault)
                                                const PopupMenuItem(
                                                  value: 'default',
                                                  child: Text('Set as default'),
                                                ),
                                              const PopupMenuItem(
                                                value: 'delete',
                                                child: Text(
                                                  'Delete',
                                                  style: TextStyle(
                                                    color: AppColors.danger,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                ),
    );
  }
}
