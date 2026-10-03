import 'package:flutter/material.dart';

/// Zusatzfarben, für die `ColorScheme` keine Rolle hat.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
  });

  // Platzhalter des Templates: Eine App ersetzt Felder und Werte durch die
  // `extra-*`-Farben ihres Design-Systems.
  static const light = AppColors(
    success: Color(0xFF1B873F),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFF9A6700),
    onWarning: Color(0xFFFFFFFF),
  );
  static const dark = AppColors(
    success: Color(0xFF7DD99A),
    onSuccess: Color(0xFF00391A),
    warning: Color(0xFFF5C26B),
    onWarning: Color(0xFF422C00),
  );

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
  }) => AppColors(
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
  );

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
