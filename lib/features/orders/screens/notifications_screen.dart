import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:customer_app/core/routing/route_paths.dart';
import 'package:customer_app/core/theme/app_tokens.dart';
import 'package:customer_app/data/models/app_notification.dart';
import 'package:customer_app/shared/widgets/app_scaffold.dart';
import 'package:customer_app/shared/widgets/app_snack_bar.dart';
import 'package:customer_app/shared/widgets/empty_state.dart';
import 'package:customer_app/shared/widgets/skeleton_box.dart';
import 'package:customer_app/state/providers.dart';

class NotificationsRoute extends ConsumerStatefulWidget {
  const NotificationsRoute({super.key});

  @override
  ConsumerState<NotificationsRoute> createState() => _NotificationsRouteState();
}

class _NotificationsRouteState extends ConsumerState<NotificationsRoute> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_refresh()));
  }

  Future<void> _refresh() async {
    if (!ref.read(appConfigProvider).isLiveApiEnabled) return;
    final hasCached = ref.read(appStateProvider).orders.isNotEmpty;
    if (!hasCached && mounted) setState(() => _loading = true);
    try {
      await ref.read(appStateProvider.notifier).refreshOrders();
    } catch (_) {
      // Keep cached notifications if offline.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _dayLabel(DateTime dt) {
    final now = DateTime.now();
    final local = dt.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(local.year, local.month, local.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('d MMM').format(local);
  }

  String _timeLabel(DateTime dt) => DateFormat('hh:mm a').format(dt.toLocal());

  (IconData, Color, Color) _styleFor(AppNotificationCategory category) {
    switch (category) {
      case AppNotificationCategory.otp:
        return (Icons.pin_outlined, AppColors.primaryTint, AppColors.primary);
      case AppNotificationCategory.delivery:
        return (
          Icons.delivery_dining_rounded,
          AppColors.primaryTint,
          AppColors.primary,
        );
      case AppNotificationCategory.order:
        return (
          Icons.receipt_long_outlined,
          AppColors.successTint,
          AppColors.success,
        );
    }
  }

  void _openNotification(AppNotification item) {
    ref.read(appStateProvider.notifier).markNotificationRead(item.id);
    if (item.category == AppNotificationCategory.otp ||
        item.category == AppNotificationCategory.delivery) {
      context.push(Paths.orderTrackingPath(item.orderId));
    } else {
      context.push('/orders/${item.orderId}/details');
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final notifications = appState.notifications;
    final unreadCount = appState.unreadNotificationCount;

    final grouped = <String, List<AppNotification>>{};
    for (final n in notifications) {
      final label = _dayLabel(n.createdAt);
      grouped.putIfAbsent(label, () => []).add(n);
    }

    return AppScaffold(
      title: 'Notifications',
      showBack: true,
      rightLabel: unreadCount > 0 ? 'Mark all read' : null,
      onRightTap: unreadCount > 0
          ? () {
              ref.read(appStateProvider.notifier).markAllNotificationsRead();
              showAppSnackBar(
                context,
                message: 'All notifications marked as read',
              );
            }
          : null,
      child: _loading
          ? const ListSkeleton(itemCount: 5, imageSize: 44)
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _refresh,
              child: notifications.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 80),
                        EmptyState(
                          icon: Icons.notifications_none_rounded,
                          title: 'No notifications yet',
                          message:
                              'Order updates and delivery OTPs will appear here.',
                        ),
                      ],
                    )
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (!appState.notificationsEnabled)
                          Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTint,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.notifications_off_outlined,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'Push alerts are turned off. Enable them in Settings to get real-time order updates.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => context.push('/settings'),
                                  child: const Text('Settings'),
                                ),
                              ],
                            ),
                          ),
                        ...grouped.entries.map((entry) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 10, top: 6),
                                child: Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              ...entry.value.map((n) {
                                final isUnread = !appState.readNotificationIds
                                    .contains(n.id);
                                final (icon, bg, fg) = _styleFor(n.category);
                                return InkWell(
                                  onTap: () => _openNotification(n),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: isUnread
                                          ? AppColors.primaryTint
                                              .withValues(alpha: 0.35)
                                          : AppColors.background,
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.md),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: bg,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.sm,
                                            ),
                                          ),
                                          child:
                                              Icon(icon, color: fg, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      n.title,
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        fontWeight: isUnread
                                                            ? FontWeight.w800
                                                            : FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    _timeLabel(n.createdAt),
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      n.body,
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: AppColors
                                                            .textSecondary,
                                                        height: 1.35,
                                                      ),
                                                    ),
                                                  ),
                                                  if (isUnread) ...[
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      width: 7,
                                                      height: 7,
                                                      decoration:
                                                          const BoxDecoration(
                                                        color:
                                                            AppColors.primary,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          );
                        }),
                      ],
                    ),
            ),
    );
  }
}
