/// Feste Abstände. Immer diese nehmen, keine losen Zahlen im Layout.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Breitere Fenster (Desktop, Web) zeigen Inhalt nicht über die volle
  /// Breite. Siehe `core/widgets/content_width.dart`.
  static const double contentMaxWidth = 600;
  static const double formMaxWidth = 400;
}

/// Feste Eckenradien.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;
}
