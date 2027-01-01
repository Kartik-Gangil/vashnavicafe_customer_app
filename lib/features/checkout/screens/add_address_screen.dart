import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/responsive/responsive.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/shared/widgets/app_button.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/app_snack_bar.dart';
import 'package:customer_app/shared/widgets/app_text_field.dart';
import 'package:customer_app/state/providers.dart';

class AddAddressRoute extends ConsumerStatefulWidget {
  const AddAddressRoute({super.key});
  @override
  ConsumerState<AddAddressRoute> createState() => _AddAddressRouteState();
}

class _AddAddressRouteState extends ConsumerState<AddAddressRoute> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cityController = TextEditingController(text: 'Kota');
  final _stateController = TextEditingController(text: 'Rajasthan');
  final _pincodeController = TextEditingController();
  String _label = 'Home';
  bool _setDefault = true;
  String _error = '';
  bool _loading = false;

  static const _labels = ['Home', 'Work', 'Other'];

  @override
  void initState() {
    super.initState();
    final session = ref.read(appStateProvider).session;
    final restaurant = ref.read(appStateProvider).restaurant;
    _nameController.text = session?.name ?? '';
    _phoneController.text = session?.phone ?? '';
    if (restaurant?.city != null && restaurant!.city!.isNotEmpty) {
      _cityController.text = restaurant.city!;
    }
    if (restaurant?.state != null && restaurant!.state!.isNotEmpty) {
      _stateController.text = restaurant.state!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  String _normalizePhone(String raw) {
    final trimmed = raw.trim();
    if (RegExp(r'^[6-9]\d{9}$').hasMatch(trimmed)) {
      return '+91$trimmed';
    }
    return trimmed;
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final line1 = _addressLine1Controller.text.trim();
    final line2 = _addressLine2Controller.text.trim();
    final landmark = _landmarkController.text.trim();
    final city = _cityController.text.trim();
    final stateName = _stateController.text.trim();
    final pincode = _pincodeController.text.trim();

    if (phone.isNotEmpty &&
        !RegExp(r'^(\+91)?[6-9]\d{9}$').hasMatch(phone)) {
      setState(() => _error = AppStrings.enterValidMobileNumber);
      return;
    }
    if (line1.length < 3 || line1.length > 200) {
      setState(
        () => _error = 'Please enter address line 1 (3 to 200 characters).',
      );
      return;
    }
    if (city.isEmpty || city.length > 80) {
      setState(() => _error = 'Please enter your city.');
      return;
    }
    if (pincode.isNotEmpty && !RegExp(r'^\d{6}$').hasMatch(pincode)) {
      setState(() => _error = 'Please enter a valid 6-digit pincode.');
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final created = await ref.read(addressRepositoryProvider).createAddress(
            CreateAddressRequest(
              label: _label,
              recipientName: name.isEmpty ? null : name,
              recipientPhone: phone.isEmpty ? null : _normalizePhone(phone),
              addressLine1: line1,
              addressLine2: line2.isEmpty ? null : line2,
              landmark: landmark.isEmpty ? null : landmark,
              city: city,
              state: stateName.isEmpty ? null : stateName,
              postalCode: pincode.isEmpty ? null : pincode,
              isDefault: _setDefault,
            ),
          );
      if (!mounted) return;
      ref.read(appStateProvider.notifier).setSelectedAddressId(created.id);
      await ref.read(appStateProvider.notifier).refreshAddresses();
      if (!mounted) return;
      showAppSnackBar(context, message: 'Address saved');
      context.pop();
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

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: AppStrings.addAddress,
      showBack: true,
      stickyFooter: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: AppButton(
          text: AppStrings.saveAddress,
          onPressed: _save,
          loading: _loading,
        ),
      ),
      child: ContentFrame(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Label',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: _labels.map((l) {
                  final selected = _label == l;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: l == _labels.last ? 0 : 10),
                      child: InkWell(
                        onTap: () => setState(() => _label = l),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primaryTint
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color:
                                  selected ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            l,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_error.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.dangerTint,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    _error,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              AppTextField(
                label: 'Recipient Name (Optional)',
                hint: 'Recipient name',
                controller: _nameController,
                onChanged: (_) => setState(() => _error = ''),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Recipient Mobile Number (Optional)',
                hint: '+91 10-digit mobile number',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                onChanged: (_) => setState(() => _error = ''),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Address Line 1 *',
                hint: '123 MG Road, House / Flat No.',
                maxLines: 2,
                controller: _addressLine1Controller,
                onChanged: (_) => setState(() => _error = ''),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Address Line 2 (Optional)',
                hint: 'Flat 4B, Floor 2',
                controller: _addressLine2Controller,
                onChanged: (_) => setState(() => _error = ''),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Landmark (Optional)',
                hint: 'Near City Mall',
                controller: _landmarkController,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'City *',
                      hint: 'Kota',
                      controller: _cityController,
                      onChanged: (_) => setState(() => _error = ''),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'State (Optional)',
                      hint: 'Rajasthan',
                      controller: _stateController,
                      onChanged: (_) => setState(() => _error = ''),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Postal Code / Pincode (Optional)',
                hint: '324005',
                controller: _pincodeController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() => _error = ''),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: () => setState(() => _setDefault = !_setDefault),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color:
                            _setDefault ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color:
                              _setDefault ? AppColors.primary : AppColors.border,
                          width: 1.5,
                        ),
                      ),
                      child: _setDefault
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Set as default address',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
