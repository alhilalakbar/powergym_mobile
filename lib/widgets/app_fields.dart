import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    required this.label,
    super.key,
    this.errorText,
    this.helperText,
    this.keyboardType,
    this.textInputAction,
    this.enabled = true,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText, helperText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    enabled: enabled,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: label,
      errorText: errorText,
      helperText: helperText,
    ),
  );
}

class AppPasswordField extends StatelessWidget {
  const AppPasswordField({
    required this.controller,
    required this.label,
    required this.visible,
    required this.onToggle,
    super.key,
    this.enabled = true,
    this.errorText,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final bool visible, enabled;
  final VoidCallback onToggle;
  final String? errorText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    enabled: enabled,
    obscureText: !visible,
    textInputAction: textInputAction,
    onSubmitted: onSubmitted,
    decoration: InputDecoration(
      labelText: label,
      errorText: errorText,
      suffixIcon: IconButton(
        onPressed: enabled ? onToggle : null,
        icon: Icon(
          visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
      ),
    ),
  );
}
