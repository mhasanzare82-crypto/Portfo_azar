import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'typography_settings.dart';

/// Text widget for prices, balances, percentages and other numeric values.
class AppNumericText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final int? maxLines;
  final TextOverflow? overflow;

  const AppNumericText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final settings = TypographySettings.instance;
    return Text(
      data,
      textAlign: textAlign,
      textDirection: textDirection,
      textScaler: TextScaler.noScaling,
      maxLines: maxLines,
      overflow: overflow,
      style: GoogleFonts.getFont(
        settings.numberFont,
        fontSize: settings.numberSize,
      ).merge(style),
    );
  }
}
