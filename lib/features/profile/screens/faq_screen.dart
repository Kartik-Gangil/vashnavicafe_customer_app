import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';

class FaqRoute extends StatefulWidget {
  const FaqRoute({super.key});

  @override
  State<FaqRoute> createState() => _FaqRouteState();
}

class _FaqRouteState extends State<FaqRoute> {
  String _query = '';
  int? _expanded;

  static const _topics = [
    (
      title: 'Orders',
      icon: Icons.inventory_2_outlined,
      color: AppColors.primary,
      answer: 'You can track live order progress, cancel before preparation starts, or reorder past meals in one tap from My Orders.',
    ),
    (
      title: 'Payments',
      icon: Icons.account_balance_wallet_outlined,
      color: AppColors.success,
      answer: 'We accept Google Pay, PhonePe, Paytm, BHIM UPI, Credit/Debit cards, and Cash on Delivery.',
    ),
    (
      title: 'Delivery',
      icon: Icons.delivery_dining_outlined,
      color: Color(0xFFEA580C),
      answer: 'Standard delivery takes 20–30 minutes within Vaishali Nagar and nearby areas. Orders above ₹299 qualify for free delivery.',
    ),
    (
      title: 'Account & Profile',
      icon: Icons.person_outline_rounded,
      color: Color(0xFF6366F1),
      answer: 'Update your name, email, date of birth, and saved delivery addresses anytime from Profile > Personal Information.',
    ),
    (
      title: 'Offers & Rewards',
      icon: Icons.local_offer_outlined,
      color: Color(0xFFEC4899),
      answer: 'Earn 1 reward coin for every ₹10 spent. Once you reach 20 coins, redeem them directly at checkout (1 coin = ₹1).',
    ),
    (
      title: 'General',
      icon: Icons.help_outline_rounded,
      color: Color(0xFF0EA5E9),
      answer: 'Vaishnavi Cafe & Restaurant is open daily from 10:00 AM to 11:00 PM serving fresh momos, cheela, pav bhaji, and beverages.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _topics.where((t) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return t.title.toLowerCase().contains(q) || t.answer.toLowerCase().contains(q);
    }).toList();

    return AppScaffold(
      title: 'FAQ',
      showBack: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search questions...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(filtered.length, (i) {
              final topic = filtered[i];
              final isOpen = _expanded == i;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => setState(() => _expanded = isOpen ? null : i),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        child: Row(
                          children: [
                            Icon(topic.icon, size: 20, color: topic.color),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                topic.title,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                              ),
                            ),
                            Icon(
                              isOpen ? Icons.keyboard_arrow_up_rounded : Icons.chevron_right_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isOpen)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(46, 0, 14, 14),
                        child: Text(
                          topic.answer,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.45),
                        ),
                      ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primaryTint.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.primary,
                        child: Icon(Icons.question_mark_rounded, color: Colors.white, size: 18),
                      ),
                      SizedBox(width: 8),
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: Color(0xFF6366F1),
                        child: Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 17),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Still need help?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Text('Contact our support team', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 14),
                  AppButton(
                    text: 'Chat with us',
                    variant: AppButtonVariant.outline,
                    onPressed: () => context.push('/support'),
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
