import 'dart:async';

import 'package:scrubbit/core/push/push_quelle.dart';

class FakePushQuelle implements PushQuelle {
  FakePushQuelle({this.berechtigt = true, this.verteiler = true, this.start});

  final bool berechtigt;
  final bool verteiler;
  final Map<String, dynamic>? start;

  int berechtigungAufrufe = 0;
  int verteilerAufrufe = 0;
  int registrierenAufrufe = 0;
  int abmeldenAufrufe = 0;
  final endpointController = StreamController<String>.broadcast();
  final geoeffnetController =
      StreamController<Map<String, dynamic>>.broadcast();

  @override
  Future<bool> berechtigungFragen() async {
    berechtigungAufrufe++;
    return berechtigt;
  }

  @override
  Future<bool> verteilerBereit() async {
    verteilerAufrufe++;
    return verteiler;
  }

  @override
  Future<void> registrieren() async => registrierenAufrufe++;

  @override
  Future<void> abmelden() async => abmeldenAufrufe++;

  @override
  Stream<String> get endpoint => endpointController.stream;

  @override
  Stream<Map<String, dynamic>> get geoeffnet => geoeffnetController.stream;

  @override
  Future<Map<String, dynamic>?> startNachricht() async => start;
}
