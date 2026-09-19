import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';

/// Farbfelder plus Hex-Feld. Eigenes Widget, weil Material keinen
/// Farbwähler hat.
class ColorSwatchPicker extends StatefulWidget {
  const ColorSwatchPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Color value;
  final ValueChanged<Color> onChanged;

  // Bewusst feste Farben statt colorScheme: Das sind die wählbaren Werte,
  // aus denen das colorScheme erst entsteht.
  static const swatches = <Color>[
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.deepPurple,
    Colors.indigo,
    Colors.blue,
    Colors.lightBlue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lightGreen,
    Colors.lime,
    Colors.amber,
    Colors.orange,
    Colors.deepOrange,
    Colors.brown,
    Colors.blueGrey,
  ];

  static const _swatchSize = 40.0;

  /// Akzeptiert sechs Hex-Zeichen, optional mit führendem `#`.
  static Color? parseHex(String input) {
    final hex = input.trim().replaceFirst('#', '');
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
    return Color(0xFF000000 | int.parse(hex, radix: 16));
  }

  static String toHex(Color color) => (color.toARGB32() & 0xFFFFFF)
      .toRadixString(16)
      .padLeft(6, '0')
      .toUpperCase();

  @override
  State<ColorSwatchPicker> createState() => _ColorSwatchPickerState();
}

class _ColorSwatchPickerState extends State<ColorSwatchPicker> {
  late final _hexController = TextEditingController(
    text: ColorSwatchPicker.toHex(widget.value),
  );

  @override
  void didUpdateWidget(ColorSwatchPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Nur überschreiben, wenn der Text nicht schon dieselbe Farbe meint,
    // sonst springt der Cursor beim Tippen.
    if (ColorSwatchPicker.parseHex(_hexController.text) != widget.value) {
      _hexController.text = ColorSwatchPicker.toHex(widget.value);
    }
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final color in ColorSwatchPicker.swatches)
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: () => widget.onChanged(color),
                child: Container(
                  width: ColorSwatchPicker._swatchSize,
                  height: ColorSwatchPicker._swatchSize,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: color == widget.value
                      ? Icon(Icons.check, color: scheme.onPrimary)
                      : null,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _hexController,
          decoration: InputDecoration(
            labelText: l10n.themeColorLabel,
            hintText: l10n.themeHexHint,
          ),
          validator: (v) => ColorSwatchPicker.parseHex(v ?? '') == null
              ? l10n.themeHexInvalid
              : null,
          onChanged: (v) {
            final color = ColorSwatchPicker.parseHex(v);
            if (color != null) widget.onChanged(color);
          },
        ),
      ],
    );
  }
}
