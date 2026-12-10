import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:unifiedpush/unifiedpush.dart';

import 'push_quelle.dart';

final _meldungen = FlutterLocalNotificationsPlugin();
final _endpoint = StreamController<String>.broadcast();
final _geoeffnet = StreamController<Map<String, dynamic>>.broadcast();

Map<String, dynamic>? _json(String? text) {
  if (text == null) return null;
  try {
    final wert = jsonDecode(text);
    return wert is Map<String, dynamic> ? wert : null;
  } on FormatException {
    return null;
  }
}

/// In `main` aufrufen. True, wenn UnifiedPush die App nur im Hintergrund
/// gestartet hat: dann kein `runApp`.
Future<bool> pushStarten(List<String> args) async {
  if (kIsWeb || !Platform.isAndroid) return false;
  await _meldungen.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
    onDidReceiveNotificationResponse: (r) {
      final daten = _json(r.payload);
      if (daten != null) _geoeffnet.add(daten);
    },
  );
  await UnifiedPush.initialize(
    onNewEndpoint: (e, _) => _endpoint.add(e.url),
    onMessage: (m, _) => _zeigen(m.content),
  );
  return args.contains('--unifiedpush-bg');
}

Future<void> _zeigen(Uint8List inhalt) async {
  final daten = _json(utf8.decode(inhalt, allowMalformed: true));
  if (daten == null) return;
  await _meldungen.show(
    (daten['news_id'] as String? ?? '').hashCode,
    daten['titel'] as String? ?? 'ScrubbIt',
    daten['text'] as String?,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'neuigkeiten',
        'ScrubbIt',
        importance: Importance.high,
        priority: Priority.high,
      ),
    ),
    payload: jsonEncode(daten),
  );
}

/// Android-Umsetzung von [PushQuelle]; Voraussetzung ist [pushStarten] in `main`.
class UnifiedPushQuelle implements PushQuelle {
  @override
  Future<bool> berechtigungFragen() async =>
      await _meldungen
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission() ??
      false;

  @override
  Future<bool> verteilerBereit() =>
      UnifiedPush.tryUseCurrentOrDefaultDistributor();

  @override
  Future<void> registrieren() => UnifiedPush.register();

  @override
  Future<void> abmelden() => UnifiedPush.unregister();

  @override
  Stream<String> get endpoint => _endpoint.stream;

  @override
  Stream<Map<String, dynamic>> get geoeffnet => _geoeffnet.stream;

  @override
  Future<Map<String, dynamic>?> startNachricht() async {
    final start = await _meldungen.getNotificationAppLaunchDetails();
    if (start?.didNotificationLaunchApp != true) return null;
    return _json(start?.notificationResponse?.payload);
  }
}
