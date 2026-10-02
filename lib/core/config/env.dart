/// Werte, die beim Bauen per `--dart-define` reinkommen. Nie hartkodieren.
///
/// Start:
///   flutter run --dart-define=SUPABASE_URL=http://10.0.2.2:8000
///               --dart-define=SUPABASE_KEY=...
///
/// SUPABASE_KEY ist der öffentliche Schlüssel: neu "publishable key"
/// (sb_publishable_...), bei älteren Instanzen der "anon key". Beide gehen.
///
/// PORTAL_URL ist das Auth-Portal, in dem Haushalt und Konto verwaltet
/// werden. Ohne Wert gilt das produktive Portal.
///
/// Android-Emulator erreicht den PC unter 10.0.2.2, iOS-Simulator unter
/// localhost.
abstract final class Env {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseKey = String.fromEnvironment('SUPABASE_KEY');
  static const String portalUrl = String.fromEnvironment(
    'PORTAL_URL',
    defaultValue: 'https://auth.mlhomeit.de',
  );

  /// True, wenn beide Werte gesetzt sind. Ohne sie startet die App offline.
  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
