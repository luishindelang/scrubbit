import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';

/// Wird gezeigt, wenn ein Pfad zu keiner Route passt (z. B. Deep Link).
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seite nicht gefunden')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Kein Treffer für: $path'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.goNamed(AppRoute.home.name),
              child: const Text('Zur Startseite'),
            ),
          ],
        ),
      ),
    );
  }
}
