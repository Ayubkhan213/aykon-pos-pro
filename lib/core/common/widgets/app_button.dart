import 'package:flutter/material.dart';

enum AppButtonSize { small, medium, large }
enum AppButtonVariant { filled, outline, ghost }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonSize size;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? width;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.size = AppButtonSize.medium,
    this.variant = AppButtonVariant.filled,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    double height = switch (size) {
      AppButtonSize.small => 36.0,
      AppButtonSize.medium => 48.0,
      AppButtonSize.large => 60.0,
    };

    double fontSize = switch (size) {
      AppButtonSize.small => 12.0,
      AppButtonSize.medium => 14.0,
      AppButtonSize.large => 16.0,
    };

    EdgeInsets padding = switch (size) {
      AppButtonSize.small => const EdgeInsets.symmetric(horizontal: 16),
      AppButtonSize.medium => const EdgeInsets.symmetric(horizontal: 24),
      AppButtonSize.large => const EdgeInsets.symmetric(horizontal: 32),
    };

    final primaryColor = backgroundColor ?? theme.colorScheme.primary;
    final onPrimaryColor = foregroundColor ?? (variant == AppButtonVariant.filled ? theme.colorScheme.onPrimary : primaryColor);

    return SizedBox(
      height: height,
      width: width,
      child: variant == AppButtonVariant.outline
          ? OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: onPrimaryColor,
                side: BorderSide(color: primaryColor),
                padding: padding,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _buildChild(fontSize, onPrimaryColor),
            )
          : ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: variant == AppButtonVariant.ghost ? Colors.transparent : primaryColor,
                foregroundColor: onPrimaryColor,
                padding: padding,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: variant == AppButtonVariant.ghost ? 0 : 0,
              ).copyWith(
                overlayColor: MaterialStateProperty.all(onPrimaryColor.withOpacity(0.1)),
              ),
              child: _buildChild(fontSize, onPrimaryColor),
            ),
    );
  }

  Widget _buildChild(double fontSize, Color color) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: fontSize + 4),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}
