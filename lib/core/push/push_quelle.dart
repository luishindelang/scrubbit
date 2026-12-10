import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'unified_push_quelle.dart';

/// Der Push-Kanal des Geräts (UnifiedPush mit der ntfy-App als Verteiler).
abstract interface class PushQuelle {
  /// Benachrichtigungsrecht (Android 13+).
  Future<bool> berechtigungFragen();

  /// False, wenn kein Verteiler (ntfy-App) installiert ist.
  Future<bool> verteilerBereit();

  /// Fordert einen Endpoint an; er kommt danach über [endpoint].
  Future<void> registrieren();

  Future<void> abmelden();

  /// Neue Endpoint-URLs.
  Stream<String> get endpoint;

  /// Daten einer getippten Benachrichtigung.
  Stream<Map<String, dynamic>> get geoeffnet;

  /// Daten der Benachrichtigung, mit deren Tipp die App gestartet wurde.
  Future<Map<String, dynamic>?> startNachricht();
}

/// Null außerhalb von Android: dort läuft kein Push-Code.
final pushQuelleProvider = Provider<PushQuelle?>(
  (ref) => !kIsWeb && Platform.isAndroid ? UnifiedPushQuelle() : null,
);
