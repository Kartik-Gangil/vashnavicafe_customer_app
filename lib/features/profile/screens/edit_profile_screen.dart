import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/session.dart';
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
  String? _gender;
  String _error = '';
  bool _saving = false;

  bool _nameDirty = false;
  bool _emailDirty = false;
  bool _dobDirty = false;
  bool _genderDirty = false;

  static const _genders = ['Male', 'Female', 'Other'];

  void _syncFromSession(Session? session, {bool initial = false}) {
    if (session == null) return;
    if (initial || !_nameDirty) {
      _nameController.text = session.name.trim();
    }
    _phoneController.text = session.phone.trim();
    if (initial || !_emailDirty) {
      _emailController.text = session.email?.trim() ?? '';
    }
    if (initial || !_dobDirty) {
      _dobController.text = session.dob?.trim() ?? '';
    }
    if (initial || !_genderDirty) {
      final g = session.gender?.trim();
      _gender = (g != null && g.isNotEmpty) ? g : null;
    }
  }

  @override
  void initState() {
    super.initState();
    _syncFromSession(ref.read(appStateProvider).session, initial: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(appConfigProvider).isLiveApiEnabled) {
        unawaited(ref.read(appStateProvider.notifier).refreshProfile());
      }
    });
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
        _dobDirty = true;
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
    final dob = _dobController.text.trim();
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      await ref.read(appStateProvider.notifier).updateCustomerProfile(
            name: name,
            email: email.isEmpty ? null : email,
            dob: dob.isEmpty ? null : dob,
            clearDob: dob.isEmpty,
            gender: _gender,
            clearGender: _gender == null,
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
    ref.listen<Session?>(
      appStateProvider.select((s) => s.session),
      (previous, next) {
        if (!mounted || next == null) return;
        setState(() => _syncFromSession(next));
      },
    );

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
              hint: 'Enter your full name',
              controller: _nameController,
              errorText: _error.contains('name') ? _error : null,
              onChanged: (_) => setState(() {
                _nameDirty = true;
                _error = '';
              }),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Mobile Number',
              hint: 'Not linked',
              controller: _phoneController,
              readOnly: true,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Email Address',
              hint: 'Add your email address (optional)',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              errorText: _error.contains('email') ? _error : null,
              onChanged: (_) => setState(() {
                _emailDirty = true;
                _error = '';
              }),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Date of Birth (saved on this device)',
              hint: 'DD / MM / YYYY',
              controller: _dobController,
              onChanged: (_) => _dobDirty = true,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_dobController.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18, color: AppColors.textSecondary),
                      onPressed: () => setState(() {
                        _dobDirty = true;
                        _dobController.clear();
                      }),
                    ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textSecondary),
                    onPressed: _pickDob,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Gender (saved on this device)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Row(
              children: _genders.map((g) {
                final selected = _gender == g;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: g == _genders.last ? 0 : 10),
                    child: InkWell(
                      onTap: () => setState(() {
                        _genderDirty = true;
                        _gender = selected ? null : g;
                      }),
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
