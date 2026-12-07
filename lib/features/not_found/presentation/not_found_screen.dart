import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';

/// Wird gezeigt, wenn ein Pfad zu keiner Route passt (z. B. Deep Link).
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notFoundTitle)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.notFoundBody(path)),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () => context.goNamed(AppRoute.home.name),
              child: Text(l10n.notFoundBackHome),
            ),
          ],
        ),
      ),
    );
  }
}
