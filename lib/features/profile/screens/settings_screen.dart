import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:customer_app/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_snack_bar.dart';

class SettingsRoute extends ConsumerStatefulWidget {
  const SettingsRoute({super.key});

  @override
  ConsumerState<SettingsRoute> createState() => _SettingsRouteState();
}

class _SettingsRouteState extends ConsumerState<SettingsRoute> {
  String _language = 'English';
  bool _locationEnabled = true;
  String _cacheSize = '12.5 MB';

  @override
  Widget build(BuildContext context) {
    final notificationsEnabled = ref.watch(appStateProvider).notificationsEnabled;
    return AppScaffold(
      title: AppStrings.settings,
      showBack: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Preferences', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            _SettingsGroup(
              rows: [
                _SettingsItem(
                  icon: Icons.language_rounded,
                  label: 'Language',
                  trailingText: _language,
                  onTap: () {
                    setState(() => _language = _language == 'English' ? 'Hindi' : 'English');
                    showAppSnackBar(context, message: 'Language set to $_language');
                  },
                ),
                _SettingsItem(
                  icon: Icons.light_mode_outlined,
                  label: 'Theme',
                  trailingText: 'Light',
                  onTap: () => showAppSnackBar(context, message: 'Light theme active'),
                ),
                _SettingsItem(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  trailingText: notificationsEnabled ? 'On' : 'Off',
                  onTap: () async {
                    final next = !notificationsEnabled;
                    if (next) {
                      try {
                        final status = await Permission.notification.request();
                        if (!status.isGranted && !status.isProvisional) {
                          if (context.mounted) {
                            showAppSnackBar(
                              context,
                              message: 'Please allow notifications in device settings',
                            );
                          }
                          return;
                        }
                      } catch (_) {
                        // Allow preference toggle on platforms without runtime permissions.
                      }
                    }
                    await ref.read(appStateProvider.notifier).setNotificationsEnabled(next);
                    if (context.mounted) {
                      showAppSnackBar(
                        context,
                        message: next ? 'Notifications turned on' : 'Notifications turned off',
                      );
                    }
                  },
                ),
                _SettingsItem(
                  icon: Icons.location_on_outlined,
                  label: 'Location',
                  trailingText: _locationEnabled ? 'On' : 'Off',
                  onTap: () => setState(() => _locationEnabled = !_locationEnabled),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('More', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            _SettingsGroup(
              rows: [
                _SettingsItem(
                  icon: Icons.verified_user_outlined,
                  label: 'Privacy Policy',
                  onTap: () => showAppSnackBar(context, message: 'Vaishnavi Cafe respects your privacy'),
                ),
                _SettingsItem(
                  icon: Icons.description_outlined,
                  label: 'Terms & Conditions',
                  onTap: () => showAppSnackBar(context, message: 'Terms & Conditions'),
                ),
                _SettingsItem(
                  icon: Icons.help_outline_rounded,
                  label: 'Help & Support',
                  onTap: () => context.push('/support'),
                ),
                _SettingsItem(
                  icon: Icons.cleaning_services_outlined,
                  label: 'Clear Cache',
                  trailingText: _cacheSize,
                  onTap: () {
                    setState(() => _cacheSize = '0 MB');
                    showAppSnackBar(context, message: 'Cache cleared');
                  },
                ),
                _SettingsItem(
                  icon: Icons.star_outline_rounded,
                  label: 'Rate Our App',
                  onTap: () => showAppSnackBar(context, message: 'Thank you for rating Vaishnavi Cafe!'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: () => context.push('/logout'),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.logout_rounded, size: 19, color: AppColors.danger),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppStrings.logout,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.danger),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 19, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsItem {
  const _SettingsItem({
    required this.icon,
    required this.label,
    this.trailingText,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String? trailingText;
  final VoidCallback onTap;
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.rows});
  final List<_SettingsItem> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(rows.length, (i) {
          final r = rows[i];
          return Column(
            children: [
              InkWell(
                onTap: r.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Row(
                    children: [
                      Icon(r.icon, size: 19, color: AppColors.textSecondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(r.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      ),
                      if (r.trailingText != null) ...[
                        Text(r.trailingText!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(width: 4),
                      ],
                      const Icon(Icons.chevron_right_rounded, size: 19, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
              if (i != rows.length - 1) const Divider(height: 1, color: AppColors.border),
            ],
          );
        }),
      ),
    );
  }
}
