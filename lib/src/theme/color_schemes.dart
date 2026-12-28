
import 'package:flutter/material.dart';

/// Learning Hub brand colors.
abstract final class AppBrandColors {
  AppBrandColors._();

  // Primary colors
  static const Color primary = Color(0xFF4F35D9);
  static const Color primaryDark = Color(0xFF3520B8);
  static const Color primaryLight = Color(0xFF8B7CF6);

  // Secondary colors
  static const Color secondary = Color(0xFFA78BFA);
  static const Color lavender = Color(0xFFEDE9FF);

  // Background and surface colors
  static const Color background = Color(0xFFF7F6FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEDE9FF);
  static const Color border = Color(0xFFE5E1F5);

  // Text colors
  static const Color textPrimary = Color(0xFF17143A);
  static const Color textSecondary = Color(0xFF666487);
  static const Color disabled = Color(0xFFC9C5DC);

  // Gradient colors
  static const List<Color> primaryGradient = [
    Color(0xFF6045E8),
    Color(0xFF3922C5),
  ];

  static const List<Color> lavenderGradient = [
    Color(0xFFF7F6FF),
    Color(0xFFE9E4FF),
    Color(0xFFD6CCFF),
  ];
}

/// App-specific semantic colors that aren't part of
/// the standard Material ColorScheme.
///
/// Access via `context.appColors` from context_extension.dart.
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.info,
    required this.onInfo,
    this.successContainer,
    this.onSuccessContainer,
    this.warningContainer,
    this.onWarningContainer,
    this.infoContainer,
    this.onInfoContainer,
  });

  final Color success;
  final Color onSuccess;

  final Color warning;
  final Color onWarning;

  final Color info;
  final Color onInfo;

  final Color? successContainer;
  final Color? onSuccessContainer;

  final Color? warningContainer;
  final Color? onWarningContainer;

  final Color? infoContainer;
  final Color? onInfoContainer;

  @override
  AppColorsExtension copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? info,
    Color? onInfo,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? infoContainer,
    Color? onInfoContainer,
  }) {
    return AppColorsExtension(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer:
          onSuccessContainer ?? this.onSuccessContainer,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer:
          onWarningContainer ?? this.onWarningContainer,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer:
          onInfoContainer ?? this.onInfoContainer,
    );
  }

  @override
  AppColorsExtension lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) {
      return this;
    }

    return AppColorsExtension(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,

      successContainer:
          Color.lerp(successContainer, other.successContainer, t),
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t),

      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t),
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t),

      infoContainer:
          Color.lerp(infoContainer, other.infoContainer, t),
      onInfoContainer:
          Color.lerp(onInfoContainer, other.onInfoContainer, t),
    );
  }
}

/// Semantic color palettes for light and dark themes.
class AppPalettes {
  AppPalettes._();

  static const light = AppColorsExtension(
    success: Color(0xFF2E7D32),
    onSuccess: Colors.white,
    successContainer: Color(0xFFA5D6A7),
    onSuccessContainer: Color(0xFF1B5E20),

    warning: Color(0xFFED6C02),
    onWarning: Colors.white,
    warningContainer: Color(0xFFFFCC80),
    onWarningContainer: Color(0xFFE65100),

    info: Color(0xFF0288D1),
    onInfo: Colors.white,
    infoContainer: Color(0xFF81D4FA),
    onInfoContainer: Color(0xFF01579B),
  );

  static const dark = AppColorsExtension(
    success: Color(0xFF81C784),
    onSuccess: Color(0xFF003300),
    successContainer: Color(0xFF1B5E20),
    onSuccessContainer: Color(0xFFA5D6A7),

    warning: Color(0xFFFFB74D),
    onWarning: Color(0xFF5D4037),
    warningContainer: Color(0xFFE65100),
    onWarningContainer: Color(0xFFFFCC80),

    info: Color(0xFF4FC3F7),
    onInfo: Color(0xFF01579B),
    infoContainer: Color(0xFF0277BD),
    onInfoContainer: Color(0xFFE1F5FE),
  );
}

/// Access semantic colors via `context.appColors`.
/// Access brand colors via `AppBrandColors`.
