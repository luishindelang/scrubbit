/// Alle Routen-Pfade und -Namen an einem Ort.
/// Navigieren mit `context.goNamed(AppRoute.settings.name)`.
enum AppRoute {
  home('/'),
  settings('/settings'),
  household('/settings/household'),
  themes('/settings/themes'),
  themeEdit('/settings/themes/edit'),
  login('/login');

  const AppRoute(this.path);

  final String path;
}
