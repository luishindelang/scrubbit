import 'package:flutter_template/features/notes/data/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toJson und fromJson ergeben dieselbe Notiz', () {
    final note = Note(
      id: '1',
      title: 'Einkaufen',
      body: 'Milch, Brot',
      createdAt: DateTime(2026, 1, 2, 3, 4, 5),
    );

    final restored = Note.fromJson(note.toJson());

    expect(restored.id, note.id);
    expect(restored.title, note.title);
    expect(restored.body, note.body);
    expect(restored.createdAt, note.createdAt);
  });
}
