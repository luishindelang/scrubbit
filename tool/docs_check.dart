// Wächter für die Anleitungs-Dateien (CLAUDE.md, Skills, Agents).
//
// Prüft zwei Dinge, die eine Maschine sicher kann:
//   1. Zeilen-Limits. Anhängen soll teuer sein, Löschen billig.
//   2. Jeder Pfad in Backticks muss existieren. Fängt umbenannte Dateien.
//
// Aufruf: dart run tool/docs_check.dart
// Exit 0 = alles gut, Exit 1 = Verstöße (werden aufgelistet).

import 'dart:io';

/// Harte Obergrenzen in Zeilen. Ziel ist deutlich darunter.
const _limits = <String, int>{
  'CLAUDE.md': 120, // Wurzel: Ziel 50–100
  'folder': 30, // lib/**/CLAUDE.md, test/CLAUDE.md
  'skill': 60, // .claude/skills/*/SKILL.md
  'agent': 80, // .claude/agents/*.md
};

void main() {
  final problems = <String>[];

  for (final file in _docFiles()) {
    final rel = file.path.replaceAll('\\', '/');
    final lines = file.readAsLinesSync();

    final limit = _limitFor(rel);
    if (lines.length > limit) {
      problems.add(
        '$rel: ${lines.length} Zeilen, erlaubt $limit. '
        'Kürzen oder Veraltetes löschen, nicht erweitern.',
      );
    }

    for (var i = 0; i < lines.length; i++) {
      for (final path in _pathsIn(lines[i])) {
        if (!_exists(path, file.parent)) {
          problems.add(
            '$rel:${i + 1}: Pfad `$path` existiert nicht. '
            'Zeile aktualisieren oder löschen.',
          );
        }
      }
    }
  }

  if (problems.isEmpty) {
    stdout.writeln('docs_check: ok');
    return;
  }
  stderr.writeln('docs_check: ${problems.length} Problem(e)');
  problems.forEach(stderr.writeln);
  exit(1);
}

Iterable<File> _docFiles() sync* {
  yield File('CLAUDE.md');
  for (final dir in ['lib', 'test', '.claude']) {
    final d = Directory(dir);
    if (!d.existsSync()) continue;
    for (final entity in d.listSync(recursive: true)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      final rel = entity.path.replaceAll('\\', '/');
      // Worktrees sind eigene Checkouts mit eigener Wurzel-CLAUDE.md.
      if (rel.contains('.claude/worktrees/')) continue;
      final isDoc =
          name == 'CLAUDE.md' ||
          name == 'SKILL.md' ||
          rel.contains('/.claude/agents/') ||
          rel.startsWith('.claude/agents/');
      if (isDoc && name.endsWith('.md')) yield entity;
    }
  }
}

int _limitFor(String rel) {
  if (rel == 'CLAUDE.md') return _limits['CLAUDE.md']!;
  if (rel.contains('.claude/skills/')) return _limits['skill']!;
  if (rel.contains('.claude/agents/')) return _limits['agent']!;
  return _limits['folder']!;
}

final _backtick = RegExp(r'`([^`]+)`');

/// Backtick-Inhalte, die wie ein Datei- oder Ordnerpfad aussehen.
/// Platzhalter (`<name>`, `*`, `{a,b}`), Befehle, URLs und Paket-Imports werden
/// übersprungen. Nur Pfade mit `/` zählen; bloße Dateinamen nicht.
Iterable<String> _pathsIn(String line) sync* {
  for (final m in _backtick.allMatches(line)) {
    final s = m.group(1)!.trim();
    // Mindestens zwei Segmente: `data/` ist ein Schicht-Name, kein Pfad.
    final trimmed = s.endsWith('/') ? s.substring(0, s.length - 1) : s;
    if (!trimmed.contains('/')) continue;
    if (s.contains(RegExp(r"[<>*{}|$ ()']"))) continue;
    if (s.startsWith('..') || s.startsWith('-') || s.startsWith('/')) continue;
    if (s.contains('://') || s.startsWith('package:')) continue;
    if (_gitignored.contains(s)) continue;
    yield s;
  }
}

/// Zeilen aus .gitignore, wörtlich. Solche Dateien dürfen fehlen.
final _gitignored = File('.gitignore').existsSync()
    ? File('.gitignore')
          .readAsLinesSync()
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty && !l.startsWith('#'))
          .toSet()
    : <String>{};

bool _exists(String path, Directory docDir) {
  final candidates = [path, 'lib/$path', '${docDir.path}/$path'];
  for (final c in candidates) {
    if (File(c).existsSync() || Directory(c).existsSync()) return true;
  }
  return false;
}
