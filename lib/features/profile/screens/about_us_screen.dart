import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/brand_mark.dart';

class AboutUsRoute extends StatelessWidget {
  const AboutUsRoute({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'About Us',
      showBack: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const BrandMark(size: 72),
            const SizedBox(height: 16),
            const Text(
              'Vaishnavi Cafe & Restaurant',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            const Text(
              'Delicious food, delivered with love ❤️',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'We are committed to serve you the best food with top quality ingredients and super fast delivery.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                children: [
                  _AboutRow(icon: Icons.info_outline_rounded, label: 'Version', value: '1.0.0'),
                  Divider(height: 1, color: AppColors.border),
                  _AboutRow(icon: Icons.code_rounded, label: 'Build', value: '100'),
                  Divider(height: 1, color: AppColors.border),
                  _AboutRow(
                    icon: Icons.public_rounded,
                    label: 'Website',
                    value: 'www.vaishnavicafe.com',
                    stacked: true,
                  ),
                  Divider(height: 1, color: AppColors.border),
                  _AboutRow(
                    icon: Icons.mail_outline_rounded,
                    label: 'Email',
                    value: 'support@vaishnavicafe.com',
                    stacked: true,
                  ),
                  Divider(height: 1, color: AppColors.border),
                  _AboutRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: '+91 98765 43210',
                    stacked: true,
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

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.icon,
    required this.label,
    required this.value,
    this.stacked = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        crossAxisAlignment: stacked ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 19, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          if (stacked)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(value, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            )
          else ...[
            Expanded(
              child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
            Text(value, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}
