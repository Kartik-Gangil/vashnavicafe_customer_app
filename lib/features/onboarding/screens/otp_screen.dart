import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/network/customer_api_exception.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/state/providers.dart';

class OtpRoute extends ConsumerStatefulWidget {
  const OtpRoute({super.key});
  @override
  ConsumerState<OtpRoute> createState() => _OtpRouteState();
}

class _OtpRouteState extends ConsumerState<OtpRoute> {
  String _code = '';
  String _error = '';
  bool _loading = false;
  int _seconds = AppConfig.otpResendSeconds;
  String? _phone;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _phone = ref.read(appStateProvider).registrationDraft?.phone;
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_seconds <= 0) {
        t.cancel();
      } else {
        setState(() => _seconds--);
      }
    });
  }

  void _onDigit(String digit) {
    if (_loading || _code.length >= AppConfig.otpLength) return;
    setState(() {
      _error = '';
      _code = '$_code$digit';
    });
    if (_code.length == AppConfig.otpLength) {
      _verify();
    }
  }

  void _onBackspace() {
    if (_loading || _code.isEmpty) return;
    setState(() {
      _error = '';
      _code = _code.substring(0, _code.length - 1);
    });
  }

  Future<void> _verify() async {
    if (_code.length != AppConfig.otpLength) {
      setState(() => _error = AppStrings.enterCompleteOTP);
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final config = ref.read(appConfigProvider);
      if (config.isLiveApiEnabled) {
        final session =
            await ref.read(appStateProvider.notifier).verifyOtpAndLogin(_code);
        if (!mounted) return;
        if (session.name.trim().isNotEmpty) {
          ref.read(appStateProvider.notifier).setSession(session);
          ref.read(appStateProvider.notifier).setRegistrationDraft(null);
          context.go('/home');
        } else {
          context.go('/register');
        }
      } else {
        await ref.read(authRepositoryProvider).verifyOtp(_code);
        if (mounted) context.go('/register');
      }
    } on CustomerApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.displayMessage;
        _code = '';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.incorrectOTP;
        _code = '';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    if (_seconds > 0 || _phone == null) return;
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).sendOtp(_phone!);
      if (!mounted) return;
      setState(() {
        _seconds = AppConfig.otpResendSeconds;
        _error = '';
      });
      _startCountdown();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatPhone(String? raw) {
    if (raw == null || raw.length != 10) return '+91 98765 43210';
    return '+91 ${raw.substring(0, 5)} ${raw.substring(5)}';
  }

  @override
  Widget build(BuildContext context) {
    final timerStr = '00:${_seconds.toString().padLeft(2, '0')}';
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: () => context.go('/login'),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(Icons.chevron_left_rounded, size: 28, color: AppColors.textPrimary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      AppStrings.enterOTP,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      AppStrings.weHaveSent6DigitCode,
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatPhone(_phone),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(AppConfig.otpLength, (i) {
                        final filled = i < _code.length;
                        final focused = i == _code.length && !_loading;
                        return Container(
                          width: 44,
                          height: 54,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: _error.isNotEmpty
                                  ? AppColors.danger
                                  : (focused || filled ? AppColors.primary : AppColors.border),
                              width: focused ? 1.8 : 1.2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            filled ? _code[i] : '',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primary),
                        ),
                      ),
                    if (_error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          _error,
                          style: const TextStyle(fontSize: 13, color: AppColors.danger, fontWeight: FontWeight.w500),
                        ),
                      ),
                    const SizedBox(height: 8),
                    if (_seconds > 0)
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          children: [
                            const TextSpan(text: 'Resend OTP in '),
                            TextSpan(
                              text: timerStr,
                              style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      )
                    else
                      TextButton(
                        onPressed: _resend,
                        child: const Text(
                          'Resend OTP',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Container(
              color: const Color(0xFFF3F4F6),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _KeypadRow(digits: const ['1', '2', '3'], onTap: _onDigit),
                  const SizedBox(height: 10),
                  _KeypadRow(digits: const ['4', '5', '6'], onTap: _onDigit),
                  const SizedBox(height: 10),
                  _KeypadRow(digits: const ['7', '8', '9'], onTap: _onDigit),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(child: SizedBox()),
                      const SizedBox(width: 10),
                      Expanded(child: _KeypadKey(label: '0', onTap: () => _onDigit('0'))),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _KeypadKey(
                          onTap: _onBackspace,
                          child: const Icon(Icons.backspace_outlined, size: 20, color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeypadRow extends StatelessWidget {
  const _KeypadRow({required this.digits, required this.onTap});
  final List<String> digits;
  final void Function(String) onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _KeypadKey(label: digits[0], onTap: () => onTap(digits[0]))),
        const SizedBox(width: 10),
        Expanded(child: _KeypadKey(label: digits[1], onTap: () => onTap(digits[1]))),
        const SizedBox(width: 10),
        Expanded(child: _KeypadKey(label: digits[2], onTap: () => onTap(digits[2]))),
      ],
    );
  }
}

class _KeypadKey extends StatelessWidget {
  const _KeypadKey({this.label, this.child, required this.onTap});
  final String? label;
  final Widget? child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          child: child ??
              Text(
                label ?? '',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
        ),
      ),
    );
  }
}
