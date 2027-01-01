import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../state/app_state_notifier.dart';

class _ChatMsg {
  const _ChatMsg({required this.text, required this.time, required this.fromUser});
  final String text;
  final String time;
  final bool fromUser;
}

class SupportChatRoute extends ConsumerStatefulWidget {
  const SupportChatRoute({super.key});

  @override
  ConsumerState<SupportChatRoute> createState() => _SupportChatRouteState();
}

class _SupportChatRouteState extends ConsumerState<SupportChatRoute> {
  final _controller = TextEditingController();
  final List<_ChatMsg> _messages = [
    const _ChatMsg(text: 'I have an issue with my order.', time: '08:12 PM', fromUser: true),
    const _ChatMsg(
      text: 'Hello Rahul, we\'re sorry for the inconvenience. Please share your order ID.',
      time: '08:13 PM',
      fromUser: false,
    ),
    const _ChatMsg(text: 'Order ID: VC24751236', time: '08:14 PM', fromUser: true),
    const _ChatMsg(text: 'Thank you! We are checking this for you.', time: '08:15 PM', fromUser: false),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMsg(text: text, time: 'Now', fromUser: true));
      _controller.clear();
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _messages.add(
          const _ChatMsg(
            text: 'Got it! Our support executive has received your update and will resolve it shortly.',
            time: 'Now',
            fromUser: false,
          ),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final rawName = ref.watch(appStateProvider).session?.name.trim() ?? '';
    final firstName = rawName.isNotEmpty ? rawName.split(' ').first : 'there';

    return AppScaffold(
      title: 'Support',
      showBack: true,
      stickyFooter: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'Type your message...',
                          hintStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const Icon(Icons.attach_file_rounded, size: 19, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: _send,
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 19),
              ),
            ),
          ],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hi $firstName 👋', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      const Text(
                        'How can we help\nyou today?',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.35),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.support_agent_rounded, color: Colors.white, size: 32),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Start a conversation', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          const Text(
            'Our team typically replies in a few minutes.',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          ..._messages.map((m) {
            return Align(
              alignment: m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: m.fromUser ? const Color(0xFFE6F4EA) : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: m.fromUser ? const Color(0xFFC6E7CE) : AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      m.text,
                      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, height: 1.35),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(m.time, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        if (m.fromUser) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.done_all_rounded, size: 13, color: Color(0xFF0EA5E9)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
