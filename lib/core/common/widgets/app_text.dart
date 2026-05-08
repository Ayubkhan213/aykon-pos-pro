import 'package:flutter/material.dart';

enum AppTextStyle {
  h1,
  h2,
  h3,
  bodyLarge,
  bodyMedium,
  bodySmall,
  caption,
  button,
}

class AppText extends StatelessWidget {
  final String text;
  final AppTextStyle style;
  final Color? color;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const AppText(
    this.text, {
    super.key,
    this.style = AppTextStyle.bodyMedium,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    TextStyle? textStyle = switch (style) {
      AppTextStyle.h1 => textTheme.headlineLarge,
      AppTextStyle.h2 => textTheme.headlineMedium,
      AppTextStyle.h3 => textTheme.titleLarge,
      AppTextStyle.bodyLarge => textTheme.bodyLarge,
      AppTextStyle.bodyMedium => textTheme.bodyMedium,
      AppTextStyle.bodySmall => textTheme.bodySmall,
      AppTextStyle.caption => textTheme.labelSmall,
      AppTextStyle.button => textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
    };

    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: textStyle?.copyWith(
        color: color,
        fontWeight: fontWeight,
      ),
    );
  }
}
