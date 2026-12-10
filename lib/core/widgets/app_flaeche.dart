import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'app_sheet.dart';

/// Am Handy als Sheet, sonst als Leiste rechts (520 breit, 16 Abstand zum Rand).
Future<T?> zeigeFlaeche<T>(BuildContext context, Widget inhalt) {
  if (MediaQuery.sizeOf(context).width < AppSpacing.contentMaxWidth) {
    return showAppSheet<T>(context, builder: (_) => inhalt);
  }
  return showDialog<T>(
    context: context,
    builder: (_) => Dialog(
      alignment: Alignment.centerRight,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      child: SizedBox(width: 520, child: SingleChildScrollView(child: inhalt)),
    ),
  );
}
