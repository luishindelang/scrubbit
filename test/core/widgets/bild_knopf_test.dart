import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';

void main() {
  const an = 'assets/knoepfe/done-haken.png';
  const aus = 'assets/knoepfe/done-haken-inaktiv.png';

  testWidgets('ohne onTap inaktives Bild und keine Reaktion, sonst tippbar', (
    tester,
  ) async {
    var getippt = 0;
    Future<void> zeige(VoidCallback? onTap) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: BildKnopf(
              bild: an,
              bildAus: aus,
              label: 'Übernehmen',
              onTap: onTap,
            ),
          ),
        ),
      ),
    );
    String bild() =>
        (tester.widget<Image>(find.byType(Image)).image as AssetImage)
            .assetName;

    await zeige(null);
    expect(bild(), aus);
    await tester.tap(find.byType(BildKnopf));
    expect(getippt, 0);

    await zeige(() => getippt++);
    expect(bild(), an);
    await tester.tap(find.byType(BildKnopf));
    expect(getippt, 1);
  });
}
