/// Werte, die beim Bauen per `--dart-define` reinkommen. Nie hartkodieren.
///
/// Start:
///   flutter run --dart-define=SUPABASE_URL=http://10.0.2.2:8000
///               --dart-define=SUPABASE_KEY=...
///
/// SUPABASE_KEY ist der öffentliche Schlüssel: neu "publishable key"
/// (sb_publishable_...), bei älteren Instanzen der "anon key". Beide gehen.
///
/// Android-Emulator erreicht den PC unter 10.0.2.2, iOS-Simulator unter
/// localhost.
abstract final class Env {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseKey = String.fromEnvironment('SUPABASE_KEY');

  /// True, wenn beide Werte gesetzt sind. Ohne sie startet die App offline.
  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
