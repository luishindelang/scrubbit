import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'theme_spec.dart';

/// Zentrales Theme. Aus einem [ThemeSpec] (Seed-Farbe, Ecken, Farbstil,
/// Kontrast, Dichte, Akzent) wird alles abgeleitet; [fromSpec] ist der Kern,
/// [fromSeed] die Kurzform mit Standardwerten. Neue App: [seedColor] ändern,
/// bei Bedarf [fontFamily].
///
/// Alle Material-Widgets werden hier eingestellt. Screens nutzen die normalen
/// Flutter-Widgets ohne eigenes Styling. Kein Wrapper-Widget pro Komponente.
abstract final class AppTheme {
  static const Color seedColor = Color(0xFF3F51B5);

  /// Schriftart. null = Plattform-Standard (Roboto / SF).
  static const String? fontFamily = null;

  /// Einheitliche Höhe für Knöpfe und Eingabefelder.
  static const double controlHeight = 48;

  static ThemeData get light => fromSeed(seedColor, Brightness.light);
  static ThemeData get dark => fromSeed(seedColor, Brightness.dark);

  static ThemeData fromSeed(Color seed, Brightness brightness) =>
      fromSpec(ThemeSpec(seed: seed), brightness);

  static ThemeData fromSpec(ThemeSpec spec, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: spec.seed,
      brightness: brightness,
      dynamicSchemeVariant: _variantOf(spec.variant),
      contrastLevel: spec.contrast.level,
    ).copyWith(secondary: spec.accent);
    final radiusSm = AppRadius.sm * spec.radius.factor;
    final radiusMd = AppRadius.md * spec.radius.factor;
    final radiusLg = AppRadius.lg * spec.radius.factor;

    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: fontFamily,
    );

    final shapeSm = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusSm),
    );
    final shapeMd = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMd),
    );
    final shapeLg = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusLg),
    );
    const controlSize = Size.fromHeight(controlHeight);

    final inputDecoration = InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + AppSpacing.xs,
      ),
    );

    return base.copyWith(
      // ---------- Grundlagen ----------
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: _densityOf(spec.density),
      splashFactory: InkSparkle.splashFactory,
      textTheme: base.textTheme.copyWith(
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),

      // ---------- Knöpfe ----------
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: controlSize, shape: shapeMd),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: controlSize,
          shape: shapeMd,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: controlSize,
          shape: shapeMd,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, controlHeight),
          shape: shapeMd,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(shape: shapeMd),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        highlightElevation: 0,
        shape: shapeLg,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(0, controlHeight - AppSpacing.sm),
        ),
      ),

      // ---------- Eingaben ----------
      inputDecorationTheme: inputDecoration,
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: inputDecoration,
        menuStyle: MenuStyle(
          shape: WidgetStatePropertyAll(shapeMd),
          backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainer),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSm / 2),
        ),
      ),
      sliderTheme: const SliderThemeData(
        showValueIndicator: ShowValueIndicator.onDrag,
      ),

      // ---------- Container ----------
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: shapeMd,
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        backgroundColor: scheme.surfaceContainerHigh,
        shape: shapeLg,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLow,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusLg)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shapeSm,
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: 0,
        color: scheme.surfaceContainer,
        shape: shapeMd,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          shape: WidgetStatePropertyAll(shapeMd),
          backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainer),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        textStyle: base.textTheme.bodySmall?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: shapeSm,
        side: BorderSide.none,
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.secondaryContainer,
        labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        shape: shapeMd,
        iconColor: scheme.onSurfaceVariant,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        childrenPadding: const EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.md,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),

      // ---------- Navigation ----------
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: NavigationRailThemeData(
        elevation: 0,
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        labelType: NavigationRailLabelType.all,
      ),
      tabBarTheme: TabBarThemeData(
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: scheme.outlineVariant,
      ),
      drawerTheme: DrawerThemeData(
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(
            right: Radius.circular(radiusLg),
          ),
        ),
      ),

      // ---------- Rückmeldung ----------
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        strokeCap: StrokeCap.round,
        borderRadius: BorderRadius.circular(radiusSm),
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.error,
        textColor: scheme.onError,
      ),
    );
  }

  static DynamicSchemeVariant _variantOf(ThemeVariant variant) =>
      switch (variant) {
        ThemeVariant.classic => DynamicSchemeVariant.tonalSpot,
        ThemeVariant.vibrant => DynamicSchemeVariant.vibrant,
        ThemeVariant.expressive => DynamicSchemeVariant.expressive,
        ThemeVariant.neutral => DynamicSchemeVariant.neutral,
        ThemeVariant.monochrome => DynamicSchemeVariant.monochrome,
      };

  static VisualDensity _densityOf(ThemeDensity density) => switch (density) {
    ThemeDensity.compact => VisualDensity.compact,
    ThemeDensity.standard => VisualDensity.standard,
    ThemeDensity.comfortable => VisualDensity.comfortable,
  };
}
