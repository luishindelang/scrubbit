import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/not_found/presentation/not_found_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import 'routes.dart';

/// Zentrale Router-Konfiguration.
/// Neue Seite hinzufügen: 1) Eintrag in [AppRoute], 2) GoRoute hier.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoute.home.path,
  debugLogDiagnostics: true,
  errorBuilder: (context, state) => NotFoundScreen(path: state.uri.toString()),
  routes: [
    GoRoute(
      path: AppRoute.home.path,
      name: AppRoute.home.name,
      builder: (context, state) => const HomeScreen(),
      routes: [
        // Unterroute: erscheint als '/settings', hat Zurück-Pfeil zu Home.
        GoRoute(
          path: AppRoute.settings.path.substring(1),
          name: AppRoute.settings.name,
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);
