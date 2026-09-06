import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences_provider.dart';
import '../data/note.dart';

/// Hält alle Notizen, neueste zuerst, und speichert sie dauerhaft.
final notesProvider = NotifierProvider<NotesNotifier, List<Note>>(
  NotesNotifier.new,
);

class NotesNotifier extends Notifier<List<Note>> {
  static const _key = 'notes';

  @override
  List<Note> build() {
    final saved = ref.watch(preferencesProvider).getStringList(_key) ?? [];
    return saved
        .map((line) => Note.fromJson(jsonDecode(line) as Map<String, dynamic>))
        .toList();
  }

  Future<void> add({required String title, required String body}) async {
    final now = DateTime.now();
    final note = Note(
      id: now.microsecondsSinceEpoch.toString(),
      title: title,
      body: body,
      createdAt: now,
    );
    // Vorn einfügen statt nach Zeit sortieren: zwei schnelle `add` können
    // denselben Zeitstempel haben und sollen trotzdem die Reihenfolge behalten.
    await _save([note, ...state]);
  }

  Future<void> remove(String id) async {
    await _save(state.where((n) => n.id != id).toList());
  }

  Future<void> _save(List<Note> notes) async {
    state = notes;
    await ref
        .read(preferencesProvider)
        .setStringList(_key, notes.map((n) => jsonEncode(n.toJson())).toList());
  }
}
