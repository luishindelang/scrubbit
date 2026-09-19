import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import 'color_picker_dialog.dart';

/// Zeile für eine Farbrolle: Tap öffnet den Farbwähler, Reset löscht den
/// Override, sodass die Farbe wieder aus der Grundfarbe abgeleitet wird.
class ColorRow extends StatelessWidget {
  const ColorRow({
    super.key,
    required this.label,
    required this.value,
    required this.derived,
    required this.onChanged,
    this.onReset,
  });

  final String label;
  final Color? value;
  final Color derived;
  final ValueChanged<Color> onChanged;
  final VoidCallback? onReset;

  Future<void> _pick(BuildContext context) async {
    final color = await ColorPickerDialog.show(
      context,
      initial: value ?? derived,
    );
    if (color != null) onChanged(color);
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      onTap: () => _pick(context),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            IconButton(
              icon: const Icon(Icons.restart_alt),
              tooltip: context.l10n.themeColorReset,
              onPressed: onReset,
            ),
          // Die Farbe selbst ist der angezeigte Wert, kein Styling. Der Rand
          // hält den Kreis sichtbar, wenn die Farbe dem Hintergrund gleicht.
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: CircleAvatar(backgroundColor: value ?? derived),
          ),
        ],
      ),
    );
  }
}
