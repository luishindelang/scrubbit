import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/punkte/punkte_provider.dart';
import '../../../core/punkte/punkte_verlauf.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/person_avatar.dart';
import '../../../core/widgets/segment_schalter.dart';

const _hoehe = 240.0;
const _avatar = 28.0;
// Rechts vom Plot bleibt Platz für Avatar, Stand und Krone.
const _randRechts = 104.0;

/// Punktestand je Person als Stufen-Linien über die Zeit; scrollt nicht selbst.
class PunkteGrafik extends ConsumerStatefulWidget {
  const PunkteGrafik({super.key, this.jetzt});

  /// Nur für Tests: feste Uhrzeit.
  final DateTime? jetzt;

  @override
  ConsumerState<PunkteGrafik> createState() => _PunkteGrafikState();
}

class _PunkteGrafikState extends ConsumerState<PunkteGrafik> {
  var _zeitraum = PunkteZeitraum.woche;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final members = ref.watch(membersProvider);
    final stand = ref.watch(punktestandProvider);
    final buchungen = ref.watch(buchungenProvider);
    final fehler = [members, stand, buchungen].where((a) => a.hasError);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.punkteGrafikTitel, style: text.titleLarge),
            ),
            SegmentSchalter<PunkteZeitraum>(
              klein: true,
              optionen: {
                PunkteZeitraum.woche: l10n.startWocheKurz,
                PunkteZeitraum.monat: l10n.startMonatKurz,
                PunkteZeitraum.gesamt: l10n.punkteGesamt,
              },
              gewaehlt: _zeitraum,
              onGewaehlt: (z) => setState(() => _zeitraum = z),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (fehler.isNotEmpty)
          Text(l10n.punkteGrafikFehler)
        else if (!members.hasValue || !stand.hasValue || !buchungen.hasValue)
          const Center(child: CircularProgressIndicator())
        else if (members.requireValue.isEmpty)
          Text(l10n.punkteGrafikLeer)
        else
          _Karte(
            members: members.requireValue,
            stand: stand.requireValue,
            buchungen: buchungen.requireValue,
            zeitraum: _zeitraum,
            jetzt: widget.jetzt ?? DateTime.now(),
          ),
      ],
    );
  }
}

class _Karte extends StatelessWidget {
  const _Karte({
    required this.members,
    required this.stand,
    required this.buchungen,
    required this.zeitraum,
    required this.jetzt,
  });

  final List<Member> members;
  final Map<String, int> stand;
  final List<Buchung> buchungen;
  final PunkteZeitraum zeitraum;
  final DateTime jetzt;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final von = fensterStart(buchungen, zeitraum, jetzt);
    final reihen = [
      for (final m in members)
        (
          member: m,
          farbe: parseHexColor(m.farbe) ?? scheme.primary,
          punkte: stufenReihe(
            buchungen,
            m.userId,
            stand[m.userId] ?? 0,
            von,
            jetzt,
          ),
        ),
    ];
    final werte = [
      for (final r in reihen)
        for (final p in r.punkte) p.wert,
    ];
    final skala = _Skala(werte);
    final hoechster = reihen
        .map((r) => stand[r.member.userId] ?? 0)
        .fold<int>(0, math.max);
    // Avatare gegeneinander verschieben, damit sie sich nicht überdecken.
    final enden = [...reihen]
      ..sort(
        (a, b) => (stand[b.member.userId] ?? 0).compareTo(
          stand[a.member.userId] ?? 0,
        ),
      );
    var letzte = -_avatar - 2;
    final oben = <String, double>{};
    for (final r in enden) {
      final y = skala.y(stand[r.member.userId] ?? 0, _hoehe);
      letzte = math.max(y, letzte + _avatar + 2);
      oben[r.member.userId] = letzte;
    }
    final tag = DateFormat.Md(Localizations.localeOf(context).toString());
    final label = reihen
        .map((r) => '${r.member.name} ${stand[r.member.userId] ?? 0}')
        .join(', ');

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 36,
                height: _hoehe,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final v in skala.marken)
                      Positioned(
                        right: 0,
                        top: skala.y(v, _hoehe) - 8,
                        child: Text(
                          '$v',
                          style: text.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  label: context.l10n.punkteGrafikSemantik(label),
                  child: Padding(
                    padding: const EdgeInsets.only(right: _randRechts),
                    child: SizedBox(
                      height: _hoehe,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _LinienPainter(
                                reihen: [
                                  for (final r in reihen) (r.farbe, r.punkte),
                                ],
                                skala: skala,
                                von: von,
                                bis: jetzt,
                                gitter: scheme.outlineVariant,
                              ),
                            ),
                          ),
                          for (final r in enden)
                            Positioned(
                              left: 0,
                              right: -_randRechts + 14,
                              top: oben[r.member.userId]! - _avatar / 2,
                              child: _Ende(
                                member: r.member,
                                punkte: stand[r.member.userId] ?? 0,
                                krone:
                                    hoechster > 0 &&
                                    (stand[r.member.userId] ?? 0) == hoechster,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(left: 44, right: _randRechts),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(tag.format(von.toLocal()), style: text.labelSmall),
                Text(tag.format(jetzt.toLocal()), style: text.labelSmall),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              for (final r in reihen)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: r.farbe,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Text(r.member.name, style: text.labelMedium),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Ende extends StatelessWidget {
  const _Ende({
    required this.member,
    required this.punkte,
    required this.krone,
  });

  final Member member;
  final int punkte;
  final bool krone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Weißer Ring hebt den Avatar von der Linie ab.
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: scheme.surfaceContainerLowest,
                width: 3,
              ),
            ),
            child: PersonAvatar(member: member, radius: _avatar / 2),
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Text('$punkte', style: Theme.of(context).textTheme.titleMedium),
          if (krone)
            Icon(
              Icons.workspace_premium_rounded,
              size: 20,
              color: scheme.tertiary,
            ),
        ],
      ),
    );
  }
}

/// Senkrechte Skala: etwa vier Schritte, Null immer dabei, Minus möglich (Strafpunkte).
class _Skala {
  _Skala(List<int> werte) {
    final hoch = werte.fold<int>(0, math.max);
    final tief = werte.fold<int>(0, math.min);
    var schritt = 5;
    while ((hoch - tief) / schritt > 4) {
      schritt = switch (schritt.toString()[0]) {
        '2' => schritt * 5 ~/ 2,
        _ => schritt * 2,
      };
    }
    oben = math.max(schritt, (hoch / schritt).ceil() * schritt);
    unten = (tief / schritt).floor() * schritt;
    marken = [for (var v = unten; v <= oben; v += schritt) v];
  }

  late final int oben;
  late final int unten;
  late final List<int> marken;

  double y(num wert, double hoehe) => (oben - wert) / (oben - unten) * hoehe;
}

class _LinienPainter extends CustomPainter {
  _LinienPainter({
    required this.reihen,
    required this.skala,
    required this.von,
    required this.bis,
    required this.gitter,
  });

  final List<(Color, List<({DateTime t, int wert})>)> reihen;
  final _Skala skala;
  final DateTime von;
  final DateTime bis;
  final Color gitter;

  @override
  void paint(Canvas canvas, Size size) {
    final linie = Paint()
      ..color = gitter
      ..strokeWidth = 1;
    for (final v in skala.marken) {
      final y = skala.y(v, size.height);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linie);
    }
    final spanne = math.max(1, bis.difference(von).inMilliseconds);
    for (final (farbe, punkte) in reihen) {
      final pfad = Path();
      for (var i = 0; i < punkte.length; i++) {
        final p = punkte[i];
        final x = p.t.difference(von).inMilliseconds / spanne * size.width;
        final o = Offset(x, skala.y(p.wert, size.height));
        i == 0 ? pfad.moveTo(o.dx, o.dy) : pfad.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        pfad,
        Paint()
          ..color = farbe
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_LinienPainter old) =>
      old.reihen != reihen || old.von != von || old.bis != bis;
}
