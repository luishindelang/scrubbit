import 'dart:math';

import 'package:flutter/material.dart';

int halbePunkte(int punkte) => max(1, punkte ~/ 2);

/// Erledigt nach dem letzten Tag des geplanten Zeitraums (nur der Tag zählt).
bool spaetErledigt({
  required DateTimeRange geplant,
  required DateTime erledigtAm,
}) => DateUtils.dateOnly(erledigtAm).isAfter(DateUtils.dateOnly(geplant.end));

/// Ob für diese Aufgabe Strafe gilt: Schalter an und wichtig (oder als wichtig gewertet).
bool strafeGilt({
  required bool wichtig,
  bool strafpunkte = true,
  bool verpasstWichtig = false,
}) => strafpunkte && (wichtig || verpasstWichtig);

int punkteFuer({
  required int punkte,
  required bool wichtig,
  required DateTimeRange? geplant,
  required DateTime erledigtAm,
  bool strafpunkte = true,
  bool verpasstWichtig = false,
}) =>
    geplant != null &&
        spaetErledigt(geplant: geplant, erledigtAm: erledigtAm) &&
        strafeGilt(
          wichtig: wichtig,
          strafpunkte: strafpunkte,
          verpasstWichtig: verpasstWichtig,
        )
    ? halbePunkte(punkte)
    : punkte;
