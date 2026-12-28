import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/core/responsive/responsive.dart';
import 'package:customer_app/core/routing/route_paths.dart';
import 'package:customer_app/core/strings/app_strings.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/state/providers.dart';

class ProfileRoute extends ConsumerStatefulWidget {
  const ProfileRoute({super.key});

  @override
  ConsumerState<ProfileRoute> createState() => _ProfileRouteState();
}

class _ProfileRouteState extends ConsumerState<ProfileRoute> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(appConfigProvider).isLiveApiEnabled) {
        unawaited(ref.read(appStateProvider.notifier).refreshProfile());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final session = appState.session;
    final coins = appState.rewardCoins;
    final name = (session?.name.isNotEmpty ?? false) ? session!.name : 'Rahul Sharma';
    final phone = (session?.phone.isNotEmpty ?? false) ? session!.phone : '9876543210';
    final email = (session?.email?.isNotEmpty ?? false) ? session!.email! : 'rahul@gmail.com';

    return AppScaffold(
      title: AppStrings.profile,
      rightAction: IconButton(
        icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
        onPressed: () => context.push('/notifications'),
      ),
      child: ContentFrame(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2),
                      ),
                      child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 42),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => context.push('/profile/edit'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.edit_outlined, size: 16, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(phone, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    Text(email, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              InkWell(
                onTap: () => context.push('/rewards'),
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.coinBg,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.coinGold.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.monetization_on_rounded, color: AppColors.coinGold, size: 28),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$coins', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                          const Text(AppStrings.myCoins, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Text('My Account', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              _MenuCard(
                items: [
                  (icon: Icons.person_outline_rounded, label: 'Personal Information', onTap: () => context.push('/profile/edit')),
                  (icon: Icons.location_on_outlined, label: 'Addresses', onTap: () => context.push(Paths.checkoutAddress)),
                  (icon: Icons.account_balance_wallet_outlined, label: 'Payment Methods', onTap: () => context.push(Paths.checkoutPayment)),
                  (icon: Icons.credit_card_outlined, label: 'Saved Cards', onTap: () => context.push(Paths.checkoutPayment)),
                  (icon: Icons.favorite_border_rounded, label: 'My Favorites', onTap: () => context.push(Paths.favorites)),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Support & More', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              _MenuCard(
                items: [
                  (icon: Icons.headset_mic_outlined, label: 'Support', onTap: () => context.push('/support')),
                  (icon: Icons.help_outline_rounded, label: 'FAQ', onTap: () => context.push('/faq')),
                  (icon: Icons.info_outline_rounded, label: 'About Us', onTap: () => context.push('/about')),
                  (icon: Icons.settings_outlined, label: 'Settings', onTap: () => context.push('/settings')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});
  final List<({IconData icon, String label, VoidCallback onTap})> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          final item = items[i];
          return Column(
            children: [
              InkWell(
                onTap: item.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Row(
                    children: [
                      Icon(item.icon, size: 19, color: AppColors.textSecondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.label,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 19, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
              if (i != items.length - 1) const Divider(height: 1, color: AppColors.border),
            ],
          );
        }),
      ),
    );
  }
}
