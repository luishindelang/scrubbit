import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import '../core/network/network.dart';
import '../core/push/push_provider.dart';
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
    final spec = ref.watch(themePresetsProvider).active.spec;
    final locale = ref.watch(localeProvider);
    final router = ref.watch(routerProvider);
    // Push meldet sich nach Login an; ohne Backend gibt es nichts zu melden.
    if (ref.watch(hasSupabaseProvider)) ref.watch(pushProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.fromSpec(spec, Brightness.light),
      darkTheme: AppTheme.fromSpec(spec, Brightness.dark),
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
