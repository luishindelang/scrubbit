import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Gewählte Person auf dem Start, null = Alle. Wird bewusst nicht gespeichert.
final startFilterProvider = NotifierProvider.autoDispose<StartFilter, String?>(
  StartFilter.new,
);

class StartFilter extends Notifier<String?> {
  @override
  String? build() => null;

  void waehlen(String? userId) => state = userId;

  void zuruecksetzen() => state = null;
}
