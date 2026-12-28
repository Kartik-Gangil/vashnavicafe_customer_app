import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/routing/route_paths.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../state/providers.dart';

class LogoutRoute extends ConsumerWidget {
  const LogoutRoute({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: AppStrings.logout,
      showBack: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 128,
              height: 128,
              decoration: const BoxDecoration(
                color: AppColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.logout_rounded, size: 58, color: AppColors.primary),
            ),
            const SizedBox(height: 28),
            const Text(
              AppStrings.logout,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 10),
            const Text(
              AppStrings.areYouSureLogout,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.45),
            ),
            const SizedBox(height: 36),
            AppButton(
              text: AppStrings.yesLogout,
              onPressed: () async {
                ref.read(couponProvider.notifier).clear();
                await ref.read(appStateProvider.notifier).logout();
                if (context.mounted) context.go(Paths.login);
              },
            ),
            const SizedBox(height: 12),
            AppButton(
              text: AppStrings.cancel,
              variant: AppButtonVariant.outline,
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(Paths.profile);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
