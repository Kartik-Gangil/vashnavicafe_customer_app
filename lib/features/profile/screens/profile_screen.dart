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
  String? _refreshError;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(appConfigProvider).isLiveApiEnabled) {
        unawaited(_refresh());
      }
    });
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    setState(() => _refreshing = true);
    final error = await ref.read(appStateProvider.notifier).refreshProfile();
    if (!mounted) return;
    setState(() {
      _refreshing = false;
      _refreshError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final session = appState.session;
    final coins = appState.rewardCoins;
    final hasName = session?.name.trim().isNotEmpty ?? false;
    final name = hasName ? session!.name.trim() : 'Guest';
    final phone = session?.phone.trim() ?? '';
    final email = session?.email?.trim() ?? '';

    return AppScaffold(
      title: AppStrings.profile,
      rightAction: IconButton(
        icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
        onPressed: () => context.push('/notifications'),
      ),
      child: ContentFrame(
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_refreshError != null) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _refreshError!,
                            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                          ),
                        ),
                        TextButton(
                          onPressed: _refreshing ? null : _refresh,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ],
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
                      if (phone.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(phone, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                      if (email.isNotEmpty)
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
