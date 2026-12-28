import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../state/app_state_notifier.dart';

class NotificationsRoute extends ConsumerWidget {
  const NotificationsRoute({super.key});

  static const _groups = [
    (
      day: 'Today',
      items: [
        (
          title: 'Order Delivered',
          body: 'Your order VC24751236 has been delivered successfully.',
          time: '07:58 PM',
          icon: Icons.shopping_bag_outlined,
          bg: Color(0xFFECFDF5),
          fg: AppColors.success,
          unread: true,
        ),
        (
          title: 'Offer for You!',
          body: 'Flat 20% OFF on your next order. Use code: LOVE20',
          time: '06:30 PM',
          icon: Icons.local_offer_outlined,
          bg: Color(0xFFFFF1E6),
          fg: AppColors.primary,
          unread: true,
        ),
        (
          title: 'Coins Added',
          body: 'You earned 20 coins for your recent order.',
          time: '06:25 PM',
          icon: Icons.monetization_on_outlined,
          bg: Color(0xFFFFF7E6),
          fg: AppColors.coinGold,
          unread: true,
        ),
      ],
    ),
    (
      day: 'Yesterday',
      items: [
        (
          title: 'Order Confirmed',
          body: 'Your order VC24742311 is confirmed and being prepared.',
          time: '01:12 PM',
          icon: Icons.receipt_long_outlined,
          bg: Color(0xFFECFDF5),
          fg: AppColors.success,
          unread: false,
        ),
        (
          title: 'Restaurant Update',
          body: 'We have a special weekend menu for you!',
          time: '11:05 AM',
          icon: Icons.storefront_outlined,
          bg: Color(0xFFFFF1E6),
          fg: AppColors.primary,
          unread: false,
        ),
      ],
    ),
    (
      day: 'This Week',
      items: [
        (
          title: 'New Offer Unlocked',
          body: 'You unlocked FREE DELIVERY on orders above ₹199.',
          time: '18 May',
          icon: Icons.card_giftcard_outlined,
          bg: Color(0xFFECFDF5),
          fg: AppColors.success,
          unread: false,
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allRead = ref.watch(appStateProvider).notificationsRead;

    return AppScaffold(
      title: 'Notifications',
      showBack: true,
      rightLabel: 'Mark all read',
      onRightTap: () {
        ref.read(appStateProvider.notifier).markAllNotificationsRead();
        showAppSnackBar(context, message: 'All notifications marked as read');
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: _groups.map((group) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 10, top: 6),
                child: Text(
                  group.day,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
              ),
              ...group.items.map((n) {
                final showDot = n.unread && !allRead;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: n.bg,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(n.icon, color: n.fg, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(n.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                                ),
                                Text(n.time, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    n.body,
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
                                  ),
                                ),
                                if (showDot) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        }).toList(),
      ),
    );
  }
}
