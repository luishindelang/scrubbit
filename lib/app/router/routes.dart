/// Alle Routen-Pfade und -Namen an einem Ort.
/// Navigieren mit `context.goNamed(AppRoute.settings.name)`.
///
/// Je Route stehen die Canvas-Boards (Canvas „ScrubbIt“), die sie umsetzt.
/// Popups (Abhaken, Formulare, PIN, Dialoge) sind State der Seite, keine
/// Routen; Handy- und Kinder-Boards sind dieselbe Seite in anderem Layout
/// bzw. Modus.
enum AppRoute {
  /// Start: V2Start, V2StartKind, V2HandyStart, V2HandyStartKind.
  /// Popups: V2Aufgabe, V2AufgabeKind, V2AufgabeVerpasst,
  /// V2AufgabeVerpasstNormal, V2AufgabeUeberfaellig, V2Geschafft,
  /// V2Bearbeiten, V2Loeschen, V2KalenderGross, V2Neu, V2NeuWoche,
  /// V2NeuMonat, V2NeuDatum, V2NeuVorlage, V2Wiederholen,
  /// V2WiederholenWochen, V2WiederholenMonate, V2Zusammenfassung,
  /// V2Kategorien, V2Benachrichtigungen, V2Verpasst, V2Pin, V2PinAendern,
  /// V2PinCode, V2PinNeu, V2PinVergessen; Handy: V2HandyAufgabe,
  /// V2HandyAufgabeKind, V2HandyAufgabeVerpasst,
  /// V2HandyAufgabeVerpasstNormal, V2HandyGeschafft, V2HandyBearbeiten,
  /// V2HandyLoeschen, V2HandyDatum, V2HandyNeu, V2HandyWiederholen,
  /// V2HandyZusammenfassung, V2HandyKategorien, V2HandyNeuigkeiten,
  /// V2HandyVerpasst, V2HandyPin, V2HandyPinAendern, V2HandyPinCode,
  /// V2HandyPinNeu, V2HandyPinVergessen.
  /// Bausteine: V2Karte, V2Formular, V2Kalender, V2Ticket.
  home('/'),

  /// V2Uebersicht, V2UebersichtKind, V2HandyUebersicht,
  /// V2HandyUebersichtKind. Popups: V2VerlaufEintrag, V2VerlaufBearbeiten,
  /// V2Wiederherstellen, V2HandyVerlauf, V2HandyVerlaufBearbeiten,
  /// V2HandyWiederherstellen.
  uebersicht('/uebersicht'),

  /// V2ElternStatistik, V2HandyElternStatistik.
  statistik('/uebersicht/statistik'),

  /// V2Gutscheine, V2GutscheineKind, V2HandyGutscheine,
  /// V2HandyGutscheineKind. Popups: V2GutscheinNeu, V2GutscheinBearbeiten,
  /// V2GutscheinEinloesen, V2HandyGutscheinNeu, V2HandyGutscheinBearbeiten,
  /// V2HandyGutscheinEinloesen.
  gutscheine('/uebersicht/gutscheine'),

  /// V2Nutzer, V2HandyNutzer.
  nutzer('/uebersicht/nutzer'),

  /// V2KalenderMonat, V2KalenderJahr, V2KalenderKind, V2HandyKalender,
  /// V2HandyKalenderKind.
  kalender('/kalender'),

  settings('/settings'),
  themes('/settings/themes'),
  themeEdit('/settings/themes/edit'),
  login('/login');

  const AppRoute(this.path);

  final String path;

  /// Letztes Pfad-Stück, für verschachtelte `GoRoute`s.
  String get segment => path.split('/').last;
}
