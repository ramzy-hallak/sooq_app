import 'package:flutter/material.dart';

/// Text field style from the Figma design: 48 px high, 13 px radius.
InputDecoration appInputDecoration(
  BuildContext context, {
  String? labelText,
  String? hintText,
  String? errorText,
  Widget? suffixIcon,
}) {
  final scheme = Theme.of(context).colorScheme;

  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: BorderSide(color: color),
  );

  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    errorText: errorText,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsetsDirectional.symmetric(
      horizontal: 11,
      vertical: 13,
    ),
    border: border(scheme.outlineVariant),
    enabledBorder: border(scheme.outlineVariant),
    focusedBorder: border(scheme.primary),
    errorBorder: border(scheme.error),
    focusedErrorBorder: border(scheme.error),
  );
}
