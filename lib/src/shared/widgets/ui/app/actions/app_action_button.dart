import '../../../../../imports/imports.dart';

/// Shared, full-width primary action button.
///
/// It uses the onboarding gradient style by default. Passing [backgroundColor]
/// switches to a solid fill; [textColor], [borderColor], and the remaining
/// presentation properties can be overridden independently.
class AppActionButton extends StatelessWidget {
  const AppActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor,
    this.textColor = Colors.white,
    this.borderColor,
    this.borderWidth = 1.5,
    this.gradient,
    this.width = double.infinity,
    this.height = 58,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.boxShadow,
    this.icon = Icons.arrow_forward_rounded,
    this.iconSpacing = 12,
    this.fontSize = 17,
    this.fontWeight = FontWeight.w700,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color textColor;
  final Color? borderColor;
  final double borderWidth;
  final List<Color>? gradient;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final List<BoxShadow>? boxShadow;
  final IconData? icon;
  final double iconSpacing;
  final double fontSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = backgroundColor == null
        ? gradient ?? AppBrandColors.primaryGradient
        : null;
    final effectiveBackground = backgroundColor ??
        (effectiveGradient == null ? AppBrandColors.primary : null);
    final effectiveShadowColor = backgroundColor ?? AppBrandColors.primary;

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: effectiveBackground,
          gradient: effectiveGradient == null
              ? null
              : LinearGradient(colors: effectiveGradient),
          borderRadius: borderRadius,
          boxShadow: boxShadow ??
              [
                BoxShadow(
                  color: effectiveShadowColor.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: textColor,
            shape: RoundedRectangleBorder(
              borderRadius: borderRadius,
              side: borderColor == null
                  ? BorderSide.none
                  : BorderSide(color: borderColor!, width: borderWidth),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: fontSize, fontWeight: fontWeight),
              ),
              if (icon != null) ...[
                SizedBox(width: iconSpacing),
                Icon(icon, size: fontSize + 4),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
