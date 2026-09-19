import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import '../core/theme/theme.dart';
import '../features/settings/application/locale_provider.dart';
import '../features/settings/application/theme_mode_provider.dart';
import '../features/settings/application/theme_presets_provider.dart';
import 'router/app_router.dart';

/// Wurzel-Widget der App. Hier hängen Router, Theme und Sprache.
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final seed = ref.watch(themePresetsProvider).active.seed;
    final locale = ref.watch(localeProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.fromSeed(seed, Brightness.light),
      darkTheme: AppTheme.fromSeed(seed, Brightness.dark),
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
