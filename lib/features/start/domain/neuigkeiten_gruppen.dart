import 'package:flutter/material.dart' show DateUtils;

import '../../../core/neuigkeiten/neuigkeit.dart';

typedef NeuigkeitenTag = ({DateTime tag, List<Neuigkeit> eintraege});

/// Neueste zuerst, je Kalendertag eine Gruppe.
List<NeuigkeitenTag> neuigkeitenNachTag(List<Neuigkeit> liste) {
  final sortiert = [...liste]..sort((a, b) => b.am.compareTo(a.am));
  final gruppen = <NeuigkeitenTag>[];
  for (final n in sortiert) {
    final tag = DateUtils.dateOnly(n.am);
    if (gruppen.isEmpty || gruppen.last.tag != tag) {
      gruppen.add((tag: tag, eintraege: []));
    }
    gruppen.last.eintraege.add(n);
  }
  return gruppen;
}
