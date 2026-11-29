import 'package:flutter/material.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';

class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.hasError = false,
    this.keyboardType,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  final bool hasError;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final lineColor = hasError ? TAppColors.cancel : TAppColors.fieldText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          autofillHints: autofillHints,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          textInputAction: textInputAction,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: TAppColors.fieldText),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: lineColor)),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: hasError ? TAppColors.cancel : TAppColors.primary,
                width: 1.5,
              ),
            ),
            errorBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: TAppColors.cancel),
            ),
            focusedErrorBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: TAppColors.cancel, width: 1.5),
            ),
            errorStyle: const TextStyle(fontSize: 11, color: TAppColors.cancel),
          ),
        ),
      ],
    );
  }
}