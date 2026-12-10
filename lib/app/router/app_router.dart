import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/env.dart';
import '../../features/aufgaben/presentation/aufgabe_ansicht.dart';
import '../../features/aufgaben/presentation/aufgabe_formular.dart';
import '../../features/aufgaben/presentation/aufgabe_verschieben.dart';
import '../../features/aufgaben/presentation/neue_aufgabe_knopf.dart';
import '../../features/auth/application/auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/gutscheine/presentation/gutscheine_screen.dart';
import '../../features/household/presentation/household_gate.dart';
import '../../features/kalender/presentation/kalender_screen.dart';
import '../../features/modus/presentation/eltern_pin_abfrage.dart';
import '../../features/modus/presentation/pin_aendern_knopf.dart';
import '../../features/modus/presentation/schloss_knopf.dart';
import '../../features/not_found/presentation/not_found_screen.dart';
import '../../features/nutzer/presentation/nutzer_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/settings/presentation/theme_edit_screen.dart';
import '../../features/settings/presentation/themes_screen.dart';
import '../../features/start/presentation/start_screen.dart';
import '../../features/uebersicht/presentation/statistik_screen.dart';
import '../../features/uebersicht/presentation/uebersicht_screen.dart';
import 'routes.dart';

/// Startpfad. In Tests überschreiben, um direkt auf einer Seite zu landen.
final initialLocationProvider = Provider<String>((ref) => AppRoute.home.path);

/// Zentrale Router-Konfiguration.
/// Neue Seite hinzufügen: 1) Eintrag in [AppRoute], 2) GoRoute hier.
final routerProvider = Provider<GoRouter>((ref) {
  // Login-Status als Listenable, damit der Router bei Login/Logout neu
  // auswertet, ohne selbst neu gebaut zu werden (sonst geht der Verlauf
  // verloren). Ohne Backend bleibt der Wert einfach false.
  final loggedIn = ValueNotifier<bool>(false);
  ref.onDispose(loggedIn.dispose);
  if (Env.hasSupabase) {
    ref.listen(
      isLoggedInProvider,
      (_, next) => loggedIn.value = next,
      fireImmediately: true,
    );
  }

  return GoRouter(
    initialLocation: ref.watch(initialLocationProvider),
    debugLogDiagnostics: kDebugMode,
    refreshListenable: loggedIn,
    redirect: (context, state) => authRedirect(
      hasSupabase: Env.hasSupabase,
      loggedIn: loggedIn.value,
      location: state.matchedLocation,
    ),
    errorBuilder: (context, state) =>
        NotFoundScreen(path: state.uri.toString()),
    routes: [
      GoRoute(
        path: AppRoute.login.path,
        name: AppRoute.login.name,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoute.home.path,
        name: AppRoute.home.name,
        builder: (context, state) => HouseholdGate(
          child: StartScreen(
            schloss: const SchlossKnopf(),
            neueAufgabe: const NeueAufgabeKnopf(),
            aufgabeOeffnen: (c, a, t) =>
                showAufgabe(c, a, t, pinAbfrage: elternPinAbfragen),
            verschieben: showVerschieben,
          ),
        ),
        routes: [
          GoRoute(
            path: AppRoute.uebersicht.segment,
            name: AppRoute.uebersicht.name,
            builder: (context, state) => HouseholdGate(
              child: UebersichtScreen(
                aufgabeOeffnen: (c, a, t) =>
                    showAufgabe(c, a, t, pinAbfrage: elternPinAbfragen),
                neueWiederkehrend: (c) =>
                    showAufgabeFormular(c, wiederholt: true),
                zurueckholen: (c, e) =>
                    showAufgabeZurueckholen(c, e.aufgabeId!),
              ),
            ),
            routes: [
              GoRoute(
                path: AppRoute.statistik.segment,
                name: AppRoute.statistik.name,
                builder: (context, state) =>
                    const HouseholdGate(child: StatistikScreen()),
              ),
              GoRoute(
                path: AppRoute.gutscheine.segment,
                name: AppRoute.gutscheine.name,
                builder: (context, state) =>
                    const HouseholdGate(child: GutscheineScreen()),
              ),
              GoRoute(
                path: AppRoute.nutzer.segment,
                name: AppRoute.nutzer.name,
                builder: (context, state) => const HouseholdGate(
                  child: NutzerScreen(pinAendern: PinAendernKnopf()),
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoute.kalender.segment,
            name: AppRoute.kalender.name,
            builder: (context, state) => HouseholdGate(
              child: KalenderScreen(
                aufgabeId: state.uri.queryParameters['aufgabe'],
                aufgabeOeffnen: (c, a, t) =>
                    showAufgabe(c, a, t, pinAbfrage: elternPinAbfragen),
                neueAufgabeAmTag: (c, tag) =>
                    showAufgabeFormular(c, datum: tag),
              ),
            ),
          ),
          // Unterroute: erscheint als '/settings', hat Zurück-Pfeil zu Home.
          GoRoute(
            path: AppRoute.settings.segment,
            name: AppRoute.settings.name,
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: AppRoute.themes.segment,
                name: AppRoute.themes.name,
                builder: (context, state) => const ThemesScreen(),
                routes: [
                  GoRoute(
                    path: AppRoute.themeEdit.segment,
                    name: AppRoute.themeEdit.name,
                    builder: (context, state) => ThemeEditScreen(
                      presetId: state.uri.queryParameters['id'],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

/// Entscheidet, ob umgeleitet wird. Reine Funktion, damit testbar.
/// Gibt `null` zurück, wenn die Route bleiben darf.
@visibleForTesting
String? authRedirect({
  required bool hasSupabase,
  required bool loggedIn,
  required String location,
}) {
  if (!hasSupabase) return null;
  final onLogin = location == AppRoute.login.path;
  if (!loggedIn) return onLogin ? null : AppRoute.login.path;
  if (onLogin) return AppRoute.home.path;
  return null;
}
