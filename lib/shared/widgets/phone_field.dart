import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/strings/app_strings.dart';
import 'app_text_field.dart';

class PhoneField extends StatelessWidget {
  const PhoneField({super.key, required this.controller, this.errorText, this.onChanged});
  final TextEditingController controller;
  final String? errorText;
  final void Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: AppStrings.enterMobileNumber,
      hint: 'Enter mobile number',
      controller: controller,
      keyboardType: TextInputType.phone,
      errorText: errorText,
      onChanged: (value) {
        final digits = value.replaceAll(RegExp(r'\D'), '');
        onChanged?.call(digits);
      },
    );
  }
}
