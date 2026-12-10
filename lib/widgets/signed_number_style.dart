import 'package:flutter/material.dart';

/// Applies the shared sign-based color rule to displayed numeric values.
/// Zero keeps the surrounding theme's normal text color.
Color? signedNumberColor(BuildContext context, num? value) {
  if (value == null || value == 0) return null;
  return value > 0 ? Colors.green : Colors.red;
}

TextStyle signedNumberStyle(
  BuildContext context,
  num? value, {
  TextStyle? base,
}) {
  return (base ?? DefaultTextStyle.of(context).style).copyWith(
    color: signedNumberColor(context, value),
  );
}
