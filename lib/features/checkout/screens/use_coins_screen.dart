import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../../state/app_state_notifier.dart';

class UseCoinsRoute extends ConsumerStatefulWidget {
  const UseCoinsRoute({super.key});

  @override
  ConsumerState<UseCoinsRoute> createState() => _UseCoinsRouteState();
}

class _UseCoinsRouteState extends ConsumerState<UseCoinsRoute> {
  final _customController = TextEditingController();
  int _selectedCoins = 50;
  bool _isCustom = false;

  static const _presets = [20, 50, 100];

  @override
  void initState() {
    super.initState();
    final current = ref.read(appStateProvider).appliedCoins;
    if (current > 0) {
      _selectedCoins = current;
      _customController.text = '$current';
    }
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _apply(int maxCoins) {
    final coins = _isCustom ? (int.tryParse(_customController.text.trim()) ?? 0) : _selectedCoins;
    if (coins < AppConfig.minCoinsRedemption) {
      showAppSnackBar(context, message: 'Minimum ${AppConfig.minCoinsRedemption} coins required');
      return;
    }
    if (coins > maxCoins) {
      showAppSnackBar(context, message: 'You only have $maxCoins coins');
      return;
    }
    ref.read(appStateProvider.notifier).setAppliedCoins(coins);
    showAppSnackBar(context, message: '$coins coins applied (₹$coins saved)');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(appStateProvider).rewardCoins;
    final activeCoins = _isCustom ? (int.tryParse(_customController.text.trim()) ?? 0) : _selectedCoins;

    return AppScaffold(
      title: 'Use Reward Coins',
      showBack: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.coinBg,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.coinGold.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Coins Balance',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.monetization_on_rounded, color: AppColors.coinGold, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        '$balance',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Coins',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      const Spacer(),
                      Text(
                        '= ₹$balance',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'How many coins want to use?',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ..._presets.map((val) {
                  final selected = !_isCustom && _selectedCoins == val;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => setState(() {
                          _isCustom = false;
                          _selectedCoins = val;
                        }),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary : AppColors.background,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '$val',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: selected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '₹$val',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: selected ? Colors.white.withValues(alpha: 0.9) : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _isCustom = true),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _isCustom ? AppColors.primary : AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: _isCustom ? AppColors.primary : AppColors.border),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Custom',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _isCustom ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Icon(
                            Icons.edit_outlined,
                            size: 14,
                            color: _isCustom ? Colors.white : AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Row(
              children: [
                Expanded(child: Divider(color: AppColors.border)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ),
                Expanded(child: Divider(color: AppColors.border)),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _customController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (v) => setState(() {
                _isCustom = v.isNotEmpty;
              }),
              decoration: InputDecoration(
                hintText: 'Enter Coins',
                suffixText: 'Coins',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.successTint,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_offer_rounded, size: 17, color: AppColors.success),
                  const SizedBox(width: 8),
                  Text(
                    'You will save ₹$activeCoins on this order',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.success),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppButton(
              text: 'Apply Coins',
              onPressed: () => _apply(balance),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                '* Minimum 20 coins can be used',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
