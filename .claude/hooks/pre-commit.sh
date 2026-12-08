#!/bin/sh
# Läuft vor jedem Bash-Befehl von Claude Code (siehe .claude/settings.json).
# Enthält der Befehl "git commit", laufen die Anleitungs-Prüfungen.
# Exit 2 blockiert den Befehl und zeigt Claude die Meldung.

input=$(cat)
case "$input" in
  *"git commit"*) ;;
  *) exit 0 ;;
esac

out=$(dart run tool/docs_check.dart 2>&1)
if [ $? -ne 0 ]; then
  echo "Commit blockiert. Anleitungs-Dateien sind nicht aktuell oder zu lang:" >&2
  echo "$out" >&2
  echo "Erst beheben (Zeilen löschen oder ersetzen), dann erneut committen." >&2
  exit 2
fi
exit 0
