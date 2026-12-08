import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Umschalter als graue Pillen-Spur; `gewaehlt` null markiert nichts.
class SegmentSchalter<T> extends StatelessWidget {
  const SegmentSchalter({
    super.key,
    required this.optionen,
    required this.gewaehlt,
    required this.onGewaehlt,
    this.klein = false,
  });

  final Map<T, String> optionen;
  final T? gewaehlt;
  final ValueChanged<T> onGewaehlt;
  final bool klein;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurface,
      fontSize: klein ? 12 : null,
    );
    // Werte aus dem DS: Teil 34/26 hoch, Rand 4/3.
    final hoehe = klein ? 26.0 : 34.0;
    final rand = klein ? 3.0 : AppSpacing.xs;
    // Die Tippfläche bleibt 48 hoch, auch wenn die Spur flacher gezeichnet ist.
    return Stack(
      children: [
        Positioned.fill(
          child: Center(
            child: Container(
              height: hoehe + 2 * rand,
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: scheme.surfaceContainerHigh,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: rand),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final MapEntry(key: wert, value: label) in optionen.entries)
                Flexible(
                  child: Semantics(
                    button: true,
                    selected: wert == gewaehlt,
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: () => onGewaehlt(wert),
                      child: SizedBox(
                        height: kMinInteractiveDimension,
                        child: Center(
                          widthFactor: 1,
                          child: Material(
                            shape: const StadiumBorder(),
                            color: wert == gewaehlt
                                ? scheme.surfaceContainerLowest
                                : Colors.transparent,
                            elevation: wert == gewaehlt ? 1 : 0,
                            child: Container(
                              height: hoehe,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                              ),
                              child: Center(
                                widthFactor: 1,
                                child: Text(
                                  label,
                                  style: text,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
