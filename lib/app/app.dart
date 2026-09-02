import 'package:flutter/material.dart';

import '../core/theme/theme.dart';
import 'router/app_router.dart';

/// Wurzel-Widget der App. Hier hängen Router und Theme.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Flutter Template',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
