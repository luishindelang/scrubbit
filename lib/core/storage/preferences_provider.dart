import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gibt den Key-Value-Speicher (SharedPreferences) an alle Provider weiter.
/// Wird in `main.dart` beim Start mit der echten Instanz überschrieben.
/// In Tests mit einer Test-Instanz überschreiben.
final preferencesProvider = Provider<SharedPreferencesWithCache>((ref) {
  throw UnimplementedError(
    'preferencesProvider muss in main.dart überschrieben werden.',
  );
});
