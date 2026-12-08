import 'package:flutter/material.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ExtraColors liefert eine Farbe über ihren Namen', () {
    const extras = ExtraColors({'success': Color(0xFF00FF00)});

    expect(extras['success'], const Color(0xFF00FF00));
  });

  test('ExtraColors wirft bei unbekanntem Namen', () {
    const extras = ExtraColors({'success': Color(0xFF00FF00)});

    expect(() => extras['gibtsNicht'], throwsArgumentError);
  });

  test('ExtraColors.merge ersetzt vorhandene und ergänzt neue Farben', () {
    const extras = ExtraColors({
      'success': Color(0xFF000001),
      'warning': Color(0xFF000002),
    });

    final merged = extras.merge({
      'success': const Color(0xFF000003),
      'info': const Color(0xFF000004),
    });

    expect(merged.colors, {
      'success': const Color(0xFF000003),
      'warning': const Color(0xFF000002),
      'info': const Color(0xFF000004),
    });
  });

  test('ExtraColors.lerp mischt gemeinsame Farben', () {
    final middle = ExtraColors.light.lerp(ExtraColors.dark, 0.5);

    expect(ExtraColors.light.lerp(ExtraColors.dark, 0), ExtraColors.light);
    expect(ExtraColors.light.lerp(ExtraColors.dark, 1), ExtraColors.dark);
    expect(
      middle['success'],
      Color.lerp(
        ExtraColors.light['success'],
        ExtraColors.dark['success'],
        0.5,
      ),
    );
  });

  test(
    'ExtraColors.lerp übernimmt einseitige Farben von der näheren Seite',
    () {
      const a = ExtraColors({'nurA': Color(0xFF000001)});
      const b = ExtraColors({'nurB': Color(0xFF000002)});

      expect(a.lerp(b, 0.4).colors, {'nurA': const Color(0xFF000001)});
      expect(b.lerp(a, 0.4).colors, {'nurB': const Color(0xFF000002)});
      expect(a.lerp(b, 0.6).colors, {'nurB': const Color(0xFF000002)});
    },
  );

  test('ExtraColors.copyWith ersetzt die Farben', () {
    const neu = {'info': Color(0xFF123456)};

    expect(ExtraColors.light.copyWith().colors, ExtraColors.light.colors);
    expect(ExtraColors.light.copyWith(colors: neu).colors, neu);
  });

  test('ExtraColors mit gleichen Farben sind gleich', () {
    const a = ExtraColors({'success': Color(0xFF00FF00)});
    const b = ExtraColors({'success': Color(0xFF00FF00)});

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(const ExtraColors({'success': Color(0xFF0000FF)})));
  });

  testWidgets('context.extraColors liefert die Farben des Themes', (
    tester,
  ) async {
    late ExtraColors read;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) {
            read = context.extraColors;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(read, AppTheme.light.extension<ExtraColors>());
  });
}
