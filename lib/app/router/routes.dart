/// Alle Routen-Pfade und -Namen an einem Ort.
/// Navigieren mit `context.goNamed(AppRoute.settings.name)`.
enum AppRoute {
  home('/'),
  settings('/settings'),
  notes('/notes'),
  noteNew('/notes/new'),
  noteDetail('/notes/:id'),
  login('/login');

  const AppRoute(this.path);

  final String path;
}
