# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Was das hier ist

Ein Flutter-App-Template (GitHub Template Repository). Neue Apps entstehen aus diesem Repo per "Use this template".
Projektname im Code: `flutter_template` (in `pubspec.yaml`, Android/iOS-Bundle-IDs unter `com.example.flutter_template`).
Beim Ableiten einer neuen App müssen Name und Bundle-ID umbenannt werden.

Plattformen: Android, iOS, Web. Toolchain: Flutter 3.44 (stable), Dart 3.12, Lints via `flutter_lints` (`analysis_options.yaml`).

## Befehle

```bash
flutter pub get                 # Abhängigkeiten holen
flutter run                     # App starten (Gerät/Emulator wählen mit -d <id>)
flutter analyze                 # Lint + statische Analyse
flutter test                    # alle Tests
flutter test test/widget_test.dart          # eine Testdatei
flutter test --plain-name "Counter"         # einen Test nach Name
dart format .                   # Formatieren
flutter build apk|ios|web       # Release-Build
```

## Struktur

- `lib/main.dart` – Einstiegspunkt, aktuell noch die Flutter-Counter-Demo.
- `test/` – Widget-Tests (`flutter_test`).
- `android/`, `ios/`, `web/` – Plattform-Runner, normalerweise nicht anfassen außer für Bundle-ID, Icons, Permissions.

## Hinweise für Änderungen am Template

- Das Template soll generisch bleiben. Keine app-spezifische Logik, keine echten API-Keys, keine Firebase-Configs einchecken.
- `publish_to: 'none'` in `pubspec.yaml` bleibt.
