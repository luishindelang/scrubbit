import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';
import '../application/notes_provider.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notes = ref.watch(notesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notesTitle)),
      body: notes.isEmpty
          ? Center(child: Text(l10n.notesEmpty))
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return ListTile(
                  title: Text(note.title),
                  onTap: () => context.goNamed(
                    AppRoute.noteDetail.name,
                    pathParameters: {'id': note.id},
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.noteNewTitle,
        onPressed: () => context.goNamed(AppRoute.noteNew.name),
        child: const Icon(Icons.add),
      ),
    );
  }
}
