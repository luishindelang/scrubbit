import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_template/app/app.dart';
import 'package:flutter_template/app/router/app_router.dart';
import 'package:flutter_template/app/router/routes.dart';
import 'package:flutter_template/core/storage/preferences_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Leerer In-Memory-Speicher für Provider-Tests mit `ProviderContainer`.
Future<SharedPreferencesWithCache> buildTestPrefs() async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  return SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
}

/// Baut die App mit leerem In-Memory-Speicher für Widget-Tests.
/// Systemsprache ist im Test immer Deutsch, damit Texte vorhersagbar sind.
/// [initialLocation] legt fest, auf welcher Seite die App startet.
/// [overrides] werden zusätzlich an `ProviderScope.overrides` angehängt,
/// z. B. um ein Repository durch einen Fake zu ersetzen.
Future<Widget> buildTestApp({
  String? initialLocation,
  List<Override> overrides = const [],
}) async {
  TestWidgetsFlutterBinding.ensureInitialized()
      .platformDispatcher
      .localesTestValue = const [
    Locale('de'),
  ];
  final prefs = await buildTestPrefs();
  return ProviderScope(
    overrides: [
      preferencesProvider.overrideWithValue(prefs),
      initialLocationProvider.overrideWithValue(
        initialLocation ?? AppRoute.home.path,
      ),
      ...overrides,
    ],
    child: const App(),
  );
}
