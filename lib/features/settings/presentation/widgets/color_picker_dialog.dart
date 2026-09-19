import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';

/// Farbwähler mit Farbfeld, Farbton-Leiste, Hex-Feld und Schnellfarben.
/// Eigenes Widget, weil Material keinen Farbwähler hat.
class ColorPickerDialog extends StatefulWidget {
  const ColorPickerDialog({super.key, required this.initial});

  final Color initial;

  static Future<Color?> show(BuildContext context, {required Color initial}) =>
      showDialog<Color>(
        context: context,
        builder: (context) => ColorPickerDialog(initial: initial),
      );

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

  @override
  State<ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<ColorPickerDialog> {
  final _formKey = GlobalKey<FormState>();
  late Color _color = widget.initial;
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);
  late final _hexController = TextEditingController(text: toHexColor(_color));

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  // Aus dem Hex-Feld kommt die Farbe exakt; nur die HSV-Ansicht folgt, damit
  // beim Übernehmen keine Rundungsabweichung entsteht.
  void _setFromHex(String text) {
    final color = parseHexColor(text);
    if (color == null) return;
    setState(() {
      _color = color;
      _hsv = HSVColor.fromColor(color);
    });
  }

  void _setHsv(HSVColor hsv) {
    setState(() {
      _hsv = hsv;
      _color = hsv.toColor();
      _hexController.text = toHexColor(_color);
    });
  }

  void _apply() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _color);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Form(
      key: _formKey,
      child: AlertDialog(
        content: SingleChildScrollView(
          child: SizedBox(
            width: AppSpacing.formMaxWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final side =
                        constraints.maxWidth - AppSpacing.lg - AppSpacing.sm;
                    return SizedBox(
                      height: side,
                      child: Row(
                        children: [
                          SizedBox(
                            width: side,
                            child: HsvColorField(
                              value: _hsv,
                              onChanged: _setHsv,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          SizedBox(
                            width: AppSpacing.lg,
                            child: _HueBar(
                              hue: _hsv.hue,
                              onChanged: (hue) => _setHsv(_hsv.withHue(hue)),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _hexController,
                  decoration: InputDecoration(hintText: l10n.themeHexHint),
                  validator: (v) => parseHexColor(v ?? '') == null
                      ? l10n.themeHexInvalid
                      : null,
                  onChanged: _setFromHex,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final color in ColorPickerDialog.swatches)
                      InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        onTap: () => _setFromHex(toHexColor(color)),
                        child: Container(
                          width: AppSpacing.xl,
                          height: AppSpacing.xl,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
          SizedBox(
            width: AppSpacing.tileActionWidth,
            child: FilledButton(
              onPressed: _apply,
              child: Text(l10n.themeColorApply),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fläche für Sättigung (x) und Helligkeit (y) beim Farbton von [value].
class HsvColorField extends StatelessWidget {
  const HsvColorField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final HSVColor value;
  final ValueChanged<HSVColor> onChanged;

  void _update(Offset position, Size size) {
    final saturation = (position.dx / size.width).clamp(0.0, 1.0);
    final brightness = (1 - position.dy / size.height).clamp(0.0, 1.0);
    onChanged(value.withSaturation(saturation).withValue(brightness));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return GestureDetector(
          onPanDown: (d) => _update(d.localPosition, size),
          onPanUpdate: (d) => _update(d.localPosition, size),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: CustomPaint(
              size: size,
              painter: _HsvFieldPainter(
                value: value,
                markerColor: scheme.surface,
                markerOutline: scheme.onSurface,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HsvFieldPainter extends CustomPainter {
  const _HsvFieldPainter({
    required this.value,
    required this.markerColor,
    required this.markerOutline,
  });

  final HSVColor value;
  final Color markerColor;
  final Color markerOutline;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Weiß → reiner Farbton ist die Sättigungsachse, transparent → schwarz die
    // Helligkeitsachse: das sind die Nutzdaten des Farbraums, kein Styling.
    final hue = HSVColor.fromAHSV(1, value.hue, 1, 1).toColor();
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [Colors.white, hue],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black],
        ).createShader(rect),
    );

    final marker = Offset(
      value.saturation * size.width,
      (1 - value.value) * size.height,
    );
    canvas.drawCircle(
      marker,
      AppSpacing.sm,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = markerOutline,
    );
    canvas.drawCircle(
      marker,
      AppSpacing.sm,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = markerColor,
    );
  }

  @override
  bool shouldRepaint(_HsvFieldPainter old) =>
      old.value != value ||
      old.markerColor != markerColor ||
      old.markerOutline != markerOutline;
}

class _HueBar extends StatelessWidget {
  const _HueBar({required this.hue, required this.onChanged});

  final double hue;
  final ValueChanged<double> onChanged;

  void _update(Offset position, Size size) =>
      onChanged((position.dy / size.height * 360).clamp(0.0, 360.0));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return GestureDetector(
          onPanDown: (d) => _update(d.localPosition, size),
          onPanUpdate: (d) => _update(d.localPosition, size),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: CustomPaint(
              size: size,
              painter: _HueBarPainter(
                hue: hue,
                markerColor: scheme.surface,
                markerOutline: scheme.onSurface,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HueBarPainter extends CustomPainter {
  const _HueBarPainter({
    required this.hue,
    required this.markerColor,
    required this.markerOutline,
  });

  final double hue;
  final Color markerColor;
  final Color markerOutline;

  // Die Regenbogenfolge ist der Farbtonkreis selbst (0° bis 360°), also
  // Nutzdaten und kein Styling.
  static const _rainbow = [
    Color(0xFFFF0000),
    Color(0xFFFFFF00),
    Color(0xFF00FF00),
    Color(0xFF00FFFF),
    Color(0xFF0000FF),
    Color(0xFFFF00FF),
    Color(0xFFFF0000),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _rainbow,
        ).createShader(rect),
    );

    final y = hue / 360 * size.height;
    final marker = Rect.fromLTWH(
      0,
      y - AppSpacing.xs / 2,
      size.width,
      AppSpacing.xs,
    );
    canvas.drawRect(
      marker,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = markerOutline,
    );
    canvas.drawRect(
      marker,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = markerColor,
    );
  }

  @override
  bool shouldRepaint(_HueBarPainter old) =>
      old.hue != hue ||
      old.markerColor != markerColor ||
      old.markerOutline != markerOutline;
}
