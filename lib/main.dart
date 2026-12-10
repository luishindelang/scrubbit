import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/env.dart';
import 'core/push/unified_push_quelle.dart';
import 'core/storage/preferences_provider.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // UnifiedPush startet die App für Nachrichten ohne Oberfläche.
  if (await pushStarten(args)) return;

  // Die OFL verlangt, dass der Lizenztext mit den Schriften ausgeliefert wird.
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Fredoka', 'NunitoSans']) {
      final text = await rootBundle.loadString('assets/fonts/OFL-$font.txt');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });

  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );

  // Ohne --dart-define läuft die App ohne Backend. Provider, die
  // supabaseProvider lesen, werfen dann. Bewusst, damit es früh auffällt.
  if (Env.hasSupabase) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseKey,
    );
  }

  runApp(
    ProviderScope(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
      child: const App(),
    ),
  );
}
