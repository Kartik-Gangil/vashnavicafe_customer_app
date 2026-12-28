import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../state/app_state_notifier.dart';

class RewardsRoute extends ConsumerWidget {
  const RewardsRoute({super.key});

  static const _transactions = [
    (title: 'Order Delivered', date: '23 May 2024', delta: '+20', positive: true),
    (title: 'Review Submitted', date: '23 May 2024', delta: '+10', positive: true),
    (title: 'Used on Order', date: '20 May 2024', delta: '-50', positive: false),
    (title: 'Order Delivered', date: '18 May 2024', delta: '+20', positive: true),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coins = ref.watch(appStateProvider).rewardCoins;

    return AppScaffold(
      title: 'Rewards',
      showBack: true,
      stickyFooter: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: AppButton(
          text: 'Redeem Coins',
          onPressed: () => context.push('/checkout/coins'),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.coinBg,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.coinGold.withValues(alpha: 0.35)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                    child: Column(
                      children: [
                        const Text('My Coins', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.monetization_on_rounded, color: AppColors.coinGold, size: 36),
                            const SizedBox(width: 8),
                            Text(
                              '$coins',
                              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text('Available Coins', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.coinGold.withValues(alpha: 0.16),
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.lg)),
                    ),
                    child: const Text(
                      '🎉 You are saving more!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text('How it works?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(
                  child: _HowItWorksTile(
                    icon: Icons.monetization_on_rounded,
                    color: AppColors.coinGold,
                    title: 'Earn Coins',
                    subtitle: 'On every order',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _HowItWorksTile(
                    icon: Icons.card_giftcard_rounded,
                    color: Color(0xFF0EA5E9),
                    title: 'Redeem Coins',
                    subtitle: 'On payments',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _HowItWorksTile(
                    icon: Icons.savings_rounded,
                    color: AppColors.success,
                    title: 'Save More',
                    subtitle: 'On every order',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Row(
              children: [
                Text('Recent Transactions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                Spacer(),
                Text('View All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 10),
            ..._transactions.map((t) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        t.positive ? Icons.check_circle_outline_rounded : Icons.remove_circle_outline_rounded,
                        size: 20,
                        color: t.positive ? AppColors.success : AppColors.danger,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(t.date, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      Text(
                        t.delta,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: t.positive ? AppColors.success : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _HowItWorksTile extends StatelessWidget {
  const _HowItWorksTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.14), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
