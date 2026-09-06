import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../application/notes_provider.dart';

class NoteDetailScreen extends ConsumerWidget {
  const NoteDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final note = ref.watch(notesProvider).where((n) => n.id == id).firstOrNull;

    // Unbekannte ID (z. B. alter Link): leere Seite statt Absturz.
    if (note == null) {
      return Scaffold(appBar: AppBar(title: Text(l10n.notesTitle)));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(note.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: l10n.noteDeleteTooltip,
            onPressed: () async {
              await ref.read(notesProvider.notifier).remove(note.id);
              if (context.mounted) context.goNamed(AppRoute.notes.name);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(note.body),
      ),
    );
  }
}
