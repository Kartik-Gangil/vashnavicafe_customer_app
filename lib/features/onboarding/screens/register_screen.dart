import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/registration_draft.dart';
import 'package:customer_app/shared/widgets/app_button.dart';
import 'package:customer_app/shared/widgets/app_text_field.dart';
import 'package:customer_app/state/providers.dart';

class RegisterRoute extends ConsumerStatefulWidget {
  const RegisterRoute({super.key});
  @override
  ConsumerState<RegisterRoute> createState() => _RegisterRouteState();
}

class _RegisterRouteState extends ConsumerState<RegisterRoute> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _dobController = TextEditingController();
  String _error = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = ref.read(appStateProvider).registrationDraft?.name ?? '';
    _emailController.text = ref.read(appStateProvider).registrationDraft?.email ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1998, 8, 12),
      firstDate: DateTime(1940),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _dobController.text =
            '${picked.day.toString().padLeft(2, '0')} / ${picked.month.toString().padLeft(2, '0')} / ${picked.year}';
      });
    }
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.length < 2 || name.length > 50 || !RegExp(r"^[a-zA-Z\s.'-]+$").hasMatch(name)) {
      setState(() => _error = AppStrings.pleaseEnterYourName);
      return;
    }
    final email = _emailController.text.trim();
    if (email.isNotEmpty && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
      setState(() => _error = AppStrings.enterValidEmailAddress);
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final config = ref.read(appConfigProvider);
      final dob = _dobController.text.trim();
      final draftPhone = ref.read(appStateProvider).registrationDraft?.phone ?? '';
      if (config.isLiveApiEnabled) {
        final saved = await ref.read(appStateProvider.notifier).updateCustomerProfile(
              name: name,
              email: email.isEmpty ? null : email,
              dob: dob.isEmpty ? null : dob,
              clearDob: dob.isEmpty,
            );
        ref.read(appStateProvider.notifier).setRegistrationDraft(RegistrationDraft(
              phone: (saved?.phone.isNotEmpty ?? false) ? saved!.phone : draftPhone,
              name: saved?.name ?? name,
              email: saved?.email,
            ));
      } else {
        await ref.read(authRepositoryProvider).saveProfile();
        await ref.read(appStateProvider.notifier).updateCustomerProfile(
              name: name,
              email: email.isEmpty ? null : email,
              dob: dob.isEmpty ? null : dob,
              clearDob: dob.isEmpty,
            );
        ref.read(appStateProvider.notifier).setRegistrationDraft(RegistrationDraft(
              phone: draftPhone,
              name: name,
              email: email.isEmpty ? null : email,
            ));
      }
      if (mounted) context.go('/permissions/location');
    } on CustomerApiException catch (e) {
      if (mounted) setState(() => _error = e.displayMessage);
    } catch (_) {
      if (mounted) setState(() => _error = 'Failed to save profile.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => context.go('/otp'),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.chevron_left_rounded, size: 28, color: AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                AppStrings.letsGetToKnowYou,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              const Text(
                AppStrings.pleaseEnterYourDetails,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              AppTextField(
                label: AppStrings.fullName,
                hint: 'Rahul Sharma',
                showLabel: false,
                prefixIcon: const Icon(Icons.person_outline_rounded, size: 20, color: AppColors.textSecondary),
                controller: _nameController,
                errorText: _error.contains('name') ? _error : null,
                onChanged: (_) => setState(() => _error = ''),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: AppStrings.emailOptional,
                hint: 'rahul@gmail.com (Optional)',
                showLabel: false,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20, color: AppColors.textSecondary),
                controller: _emailController,
                errorText: _error.contains('email') ? _error : null,
                onChanged: (_) => setState(() => _error = ''),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: AppStrings.dateOfBirthOptional,
                hint: 'DD / MM / YYYY (Optional)',
                showLabel: false,
                prefixIcon: const Icon(Icons.calendar_today_outlined, size: 19, color: AppColors.textSecondary),
                controller: _dobController,
                onTap: _pickDob,
                onChanged: (_) => setState(() => _error = ''),
              ),
              const SizedBox(height: 28),
              AppButton(text: AppStrings.continueBtn, onPressed: _submit, loading: _loading),
            ],
          ),
        ),
      ),
    );
  }
}
