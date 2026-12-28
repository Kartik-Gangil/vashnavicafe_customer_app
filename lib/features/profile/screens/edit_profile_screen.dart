import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/shared/widgets/app_button.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/app_snack_bar.dart';
import 'package:customer_app/shared/widgets/app_text_field.dart';
import 'package:customer_app/state/providers.dart';

class EditProfileRoute extends ConsumerStatefulWidget {
  const EditProfileRoute({super.key});

  @override
  ConsumerState<EditProfileRoute> createState() => _EditProfileRouteState();
}

class _EditProfileRouteState extends ConsumerState<EditProfileRoute> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _dobController = TextEditingController();
  String _gender = 'Male';
  String _error = '';
  bool _saving = false;

  static const _genders = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    final session = ref.read(appStateProvider).session;
    _nameController.text = (session?.name.isNotEmpty ?? false) ? session!.name : 'Rahul Sharma';
    _phoneController.text = (session?.phone.isNotEmpty ?? false) ? session!.phone : '9876543210';
    _emailController.text = (session?.email?.isNotEmpty ?? false) ? session!.email! : 'rahul@gmail.com';
    _dobController.text = session?.dob ?? '12 / 08 / 1998';
    _gender = session?.gender ?? 'Male';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1998, 8, 12),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() {
        _dobController.text =
            '${picked.day.toString().padLeft(2, '0')} / ${picked.month.toString().padLeft(2, '0')} / ${picked.year}';
      });
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      setState(() => _error = AppStrings.pleaseEnterYourName);
      return;
    }
    final email = _emailController.text.trim();
    if (email.isNotEmpty && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
      setState(() => _error = AppStrings.enterValidEmailAddress);
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      await ref.read(appStateProvider.notifier).updateCustomerProfile(
            name: name,
            email: email.isEmpty ? null : email,
            dob: _dobController.text.trim(),
            gender: _gender,
          );
      if (!mounted) return;
      showAppSnackBar(context, message: 'Profile updated');
      context.pop();
    } on CustomerApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.displayMessage);
      showAppSnackBar(context, message: e.displayMessage);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, message: AppStrings.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: AppStrings.editProfile,
      showBack: true,
      rightLabel: 'Save',
      onRightTap: _saving ? null : _save,
      stickyFooter: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: AppButton(text: AppStrings.saveChanges, onPressed: _save, loading: _saving),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2),
                    ),
                    child: const Icon(Icons.person_rounded, size: 42, color: AppColors.primary),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: InkWell(
                      onTap: () => showAppSnackBar(context, message: 'Avatar picker coming soon'),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(Icons.camera_alt_outlined, size: 15, color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: AppStrings.fullName,
              controller: _nameController,
              errorText: _error.contains('name') ? _error : null,
              onChanged: (_) => setState(() => _error = ''),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Mobile Number',
              controller: _phoneController,
              readOnly: true,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Email Address',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              errorText: _error.contains('email') ? _error : null,
              onChanged: (_) => setState(() => _error = ''),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Date of Birth',
              controller: _dobController,
              suffixIcon: IconButton(
                icon: const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textSecondary),
                onPressed: _pickDob,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Gender', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Row(
              children: _genders.map((g) {
                final selected = _gender == g;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: g == _genders.last ? 0 : 10),
                    child: InkWell(
                      onTap: () => setState(() => _gender = g),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.background,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          g,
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
          ],
        ),
      ),
    );
  }
}
