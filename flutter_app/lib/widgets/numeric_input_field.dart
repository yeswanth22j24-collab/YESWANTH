import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable numeric text input styled for outdoor readability.
class NumericInputField extends StatelessWidget {
  const NumericInputField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.suffixText,
    this.prefixIcon,
    this.validator,
    this.allowDecimal = true,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? suffixText;
  final IconData? prefixIcon;
  final String? Function(String?)? validator;
  final bool allowDecimal;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          allowDecimal ? RegExp(r'^\d*\.?\d*') : RegExp(r'^\d*'),
        ),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffixText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
      ),
      validator: validator,
      onChanged: onChanged,
    );
  }
}
