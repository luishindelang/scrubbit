import 'package:flutter/material.dart';
import 'package:flutter_template/core/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void expectSameColors(AppColors actual, AppColors expected) {
    expect(actual.success, expected.success);
    expect(actual.onSuccess, expected.onSuccess);
    expect(actual.warning, expected.warning);
    expect(actual.onWarning, expected.onWarning);
  }

  test('AppColors.lerp mischt die Farben', () {
    final atStart = AppColors.light.lerp(AppColors.dark, 0);
    final atEnd = AppColors.light.lerp(AppColors.dark, 1);
    final middle = AppColors.light.lerp(AppColors.dark, 0.5);

    expectSameColors(atStart, AppColors.light);
    expectSameColors(atEnd, AppColors.dark);
    expect(
      middle.success,
      Color.lerp(AppColors.light.success, AppColors.dark.success, 0.5),
    );
    expect(
      middle.warning,
      Color.lerp(AppColors.light.warning, AppColors.dark.warning, 0.5),
    );
  });

  test('AppColors.copyWith ersetzt einzelne Farben', () {
    const neu = Color(0xFF123456);

    final copy = AppColors.light.copyWith(success: neu);

    expect(copy.success, neu);
    expect(copy.onSuccess, AppColors.light.onSuccess);
    expect(copy.warning, AppColors.light.warning);
    expect(copy.onWarning, AppColors.light.onWarning);
  });

  testWidgets('context.appColors liefert die Farben des Themes', (
    tester,
  ) async {
    late AppColors read;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) {
            read = context.appColors;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expectSameColors(read, AppColors.light);
  });
}
