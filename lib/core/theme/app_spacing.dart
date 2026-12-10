/// Feste Abstände aus dem ScrubbIt-DS (`spacing-*`). Immer diese nehmen,
/// keine losen Zahlen im Layout.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Breitere Fenster (Desktop, Web) zeigen Inhalt nicht über die volle
  /// Breite. Siehe `core/widgets/content_width.dart`.
  static const double contentMaxWidth = 600;
  static const double formMaxWidth = 400;

  /// Schmaler Bestätigungs-Dialog (Gutschein einlösen).
  static const double dialogMaxWidth = 480;

  /// Ab dieser Breite zeigt der Start drei Spalten statt eines Umschalters.
  static const double tabletMinWidth = 900;

  /// Breite für einen Knopf in `ListTile.trailing`. Nötig, weil Buttons laut
  /// Theme sonst die volle Breite nehmen und der Tile-Layout damit scheitert.
  static const double tileActionWidth = 120;
}

/// Feste Eckenradien aus dem ScrubbIt-DS (`radius-*`).
abstract final class AppRadius {
  /// Eingabefelder.
  static const double xs = 12;

  /// Knöpfe, Notiz, Aufgaben-Karte am Handy.
  static const double sm = 16;

  /// Aufgaben-Karte am Tablet.
  static const double md = 18;

  /// Gutschein-Ticket, große Kacheln.
  static const double lg = 22;

  /// Seitenleiste, Sheet, Dialoge.
  static const double xl = 28;

  /// Pillen, Chips, Segment, runde Knöpfe.
  static const double full = 999;
}
