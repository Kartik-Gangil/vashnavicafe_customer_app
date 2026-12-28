import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_tokens.dart';

class OtpField extends StatefulWidget {
  const OtpField({super.key, required this.controller, this.onCompleted});
  final TextEditingController controller;
  final void Function(String)? onCompleted;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final node in _focusNodes) node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (index) {
        return Container(
          width: 48,
          height: 56,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: _focusNodes[index].hasFocus ? AppColors.primary : AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Center(
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focusNodes[index],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 1,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              decoration: const InputDecoration(counterText: '', border: InputBorder.none, contentPadding: EdgeInsets.zero),
              onChanged: (value) {
                if (value.isNotEmpty && index < 5) _focusNodes[index + 1].requestFocus();
                if (value.isEmpty && index > 0) _focusNodes[index - 1].requestFocus();
                if (index == 5 && value.isNotEmpty) {
                  widget.onCompleted?.call(widget.controller.text);
                }
              },
            ),
          ),
        );
      }),
    );
  }
}
