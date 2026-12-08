import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'extra_colors.dart';
import 'theme_spec.dart';

/// Zentrales Theme. Aus einem [ThemeSpec] (Seed, exakte Rollen, Extras und
/// Textstile des Design-Systems, Editor-Farben, Kontrast, Regler für Ecken,
/// Dichte, Abstände und Schrift, Schatten) wird alles abgeleitet; [fromSpec] ist der Kern,
/// [fromSeed] die Kurzform mit Standardwerten. Die Werte der App stehen in
/// `scrubbitDesign`; [seedColor] muss dessen `seed` gleichen (Test prüft das).
///
/// Alle Material-Widgets werden hier eingestellt. Screens nutzen die normalen
/// Flutter-Widgets ohne eigenes Styling. Kein Wrapper-Widget pro Komponente.
abstract final class AppTheme {
  static const Color seedColor = Color(0xFF0B566C);

  static const String fontFamily = 'Nunito Sans';

  /// Einheitliche Höhe für Knöpfe und Eingabefelder.
  static const double controlHeight = 48;

  static ThemeData get light => fromSpec(ThemeSpec.standard, Brightness.light);
  static ThemeData get dark => fromSpec(ThemeSpec.standard, Brightness.dark);

  static ThemeData fromSeed(Color seed, Brightness brightness) =>
      fromSpec(ThemeSpec(seed: seed), brightness);

  static ThemeData fromSpec(ThemeSpec spec, Brightness brightness) {
    final seeded = ColorScheme.fromSeed(
      seedColor: spec.seed,
      brightness: brightness,
      contrastLevel: spec.contrast.level,
      primary: spec.primary,
      secondary: spec.secondary,
      tertiary: spec.tertiary,
      surface: spec.surface,
      error: spec.error,
    );
    // Editor-Farben kommen nach den Rollen des Design-Systems, weil sie die
    // spätere, bewusste Wahl im Theme-Editor sind.
    final withRoles = spec
        .rolesFor(brightness)
        .entries
        .fold(seeded, (scheme, role) => role.key.applyTo(scheme, role.value));
    final toned = _withRoleTones(withRoles, spec, brightness);
    final scheme = spec.surface == null
        ? toned
        : _withSurfaceTones(toned, spec.surface!);
    // Regler 0.5 = Standardradius, 1 = doppelt (Pille).
    final radiusFactor = spec.radius * 2;
    final radiusSm = AppRadius.sm * radiusFactor;
    final radiusMd = AppRadius.md * radiusFactor;
    final radiusLg = AppRadius.lg * radiusFactor;
    final radiusXs = AppRadius.xs * radiusFactor;
    final radiusXl = AppRadius.xl * radiusFactor;
    final buttonFactor = 0.5 + spec.buttonPadding;
    final inputFactor = 0.5 + spec.inputPadding;
    final listFactor = 0.5 + spec.listPadding;
    final densityValue = ((spec.density - 0.5) * 4).clamp(
      VisualDensity.minimumDensity,
      VisualDensity.maximumDensity,
    );
    // Stufen nach Höhe über dem Inhalt: Karten und Knöpfe liegen flach,
    // Navigation (auch die AppBar beim Scrollen) darüber, Menüs und Sheets
    // noch höher, Dialoge und FAB ganz oben. Stufe 1 wäre kaum zu sehen.
    final elevation = spec.shadows
        ? const _Elevations(
            card: 2,
            dialog: 6,
            fab: 6,
            sheet: 4,
            menu: 4,
            button: 2,
            nav: 3,
          )
        : const _Elevations(
            card: 0,
            dialog: 0,
            fab: 0,
            sheet: 0,
            menu: 0,
            button: 0,
            nav: 0,
          );

    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: fontFamily,
      extensions: [
        (brightness == Brightness.light ? ExtraColors.light : ExtraColors.dark)
            .merge(spec.extrasFor(brightness)),
      ],
    );
    // ThemeData kennt die Schriftgrößen erst nach `localize`; damit der
    // Schrift-Regler hier greifen kann, kommt die Geometrie gleich dazu.
    // Andersherum gemergt: englishLike hat `inherit: false` und würde Farben
    // und Schrift von `base` ersetzen.
    final sized = Typography.englishLike2021.merge(base.textTheme);
    final templateText = sized.copyWith(
      headlineLarge: sized.headlineLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
      ),
      headlineMedium: sized.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
      ),
      headlineSmall: sized.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
      titleLarge: sized.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: sized.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );
    // DS-Stile liegen über den Template-Gewichten; der Schrift-Regler wirkt
    // danach auf beide.
    final textTheme = spec.textStyles.entries
        .fold(templateText, (theme, s) => s.key.applyTo(theme, s.value))
        .apply(fontSizeFactor: spec.textScale);

    final shapeSm = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusSm),
    );
    final shapeMd = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMd),
    );
    // ScrubbIt-DS: Seitenleiste, Sheet und Dialoge haben `radius-xl`.
    final shapeXl = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusXl),
    );
    // Regler 0.5 = controlHeight, 0 = drei Viertel, 1 = fünf Viertel.
    final controlSize = Size.fromHeight(
      controlHeight * (0.75 + spec.buttonPadding * 0.5),
    );
    final buttonPadding = EdgeInsets.symmetric(
      horizontal: AppSpacing.md * buttonFactor,
    );

    final inputDecoration = InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHigh,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusXs),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusXs),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusXs),
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusXs),
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md * inputFactor,
        vertical: (AppSpacing.sm + AppSpacing.xs) * inputFactor,
      ),
    );

    return base.copyWith(
      // ---------- Grundlagen ----------
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity(
        horizontal: densityValue,
        vertical: densityValue,
      ),
      splashFactory: InkSparkle.splashFactory,
      textTheme: textTheme,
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
        scrolledUnderElevation: elevation.nav,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),

      // ---------- Knöpfe ----------
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: controlSize,
          padding: buttonPadding,
          shape: shapeSm,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: controlSize,
          padding: buttonPadding,
          shape: shapeSm,
          elevation: elevation.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: controlSize,
          padding: buttonPadding,
          shape: shapeSm,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: Size(0, controlSize.height),
          padding: buttonPadding,
          shape: shapeSm,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(shape: const CircleBorder()),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: elevation.fab,
        highlightElevation: elevation.fab,
        // ScrubbIt-DS: „Neue Aufgabe“ ist der große runde Teal-Knopf.
        shape: const CircleBorder(),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: Size(0, controlSize.height - AppSpacing.sm),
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
        elevation: elevation.card,
        color: scheme.surfaceContainerLowest,
        shape: shapeMd,
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        barrierColor: scheme.scrim,
        elevation: elevation.dialog,
        backgroundColor: scheme.surfaceContainerLowest,
        shape: shapeXl,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: elevation.sheet,
        backgroundColor: scheme.surfaceContainerLowest,
        showDragHandle: true,
        modalBarrierColor: scheme.scrim,
        dragHandleColor: scheme.outlineVariant,
        dragHandleSize: const Size(40, 5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusXl)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shapeSm,
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: elevation.menu,
        color: scheme.surfaceContainer,
        shape: shapeMd,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          elevation: WidgetStatePropertyAll(elevation.menu),
          shape: WidgetStatePropertyAll(shapeMd),
          backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainer),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
      // ScrubbIt-DS: Chips als Pille ohne Haken, gewählt = primary.
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide.none,
        showCheckmark: false,
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primary,
        // FilterChip kennt secondaryLabelStyle nicht, daher je Zustand.
        labelStyle: textTheme.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimary,
        ),
        labelPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xs * buttonFactor,
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md * listFactor,
        ),
        minVerticalPadding: AppSpacing.xs * listFactor,
        shape: shapeMd,
        iconColor: scheme.onSurfaceVariant,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md * listFactor,
        ),
        childrenPadding: EdgeInsets.only(
          left: AppSpacing.md * listFactor,
          right: AppSpacing.md * listFactor,
          bottom: AppSpacing.md * listFactor,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),

      // ---------- Navigation ----------
      navigationBarTheme: NavigationBarThemeData(
        elevation: elevation.nav,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: NavigationRailThemeData(
        elevation: elevation.nav,
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        labelType: NavigationRailLabelType.all,
      ),
      tabBarTheme: TabBarThemeData(
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: scheme.outlineVariant,
      ),
      drawerTheme: DrawerThemeData(
        elevation: elevation.nav,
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

  // `fromSeed(primary:)` usw. ersetzt nur die Hauptrolle; `on<Rolle>` und die
  // Container-Stufen kämen weiter aus dem Seed, Tonal-Buttons und gewählte
  // Chips würden die Wahl also nicht zeigen. Die Begleitfarben werden deshalb
  // aus einem Hilfs-Scheme mit der Rollenfarbe als Seed übernommen. Auch die
  // Hauptrolle selbst, weil Rollen des Design-Systems sie sonst überschreiben.
  static ColorScheme _withRoleTones(
    ColorScheme scheme,
    ThemeSpec spec,
    Brightness brightness,
  ) {
    ColorScheme tones(Color role) => ColorScheme.fromSeed(
      seedColor: role,
      brightness: brightness,
      contrastLevel: spec.contrast.level,
    );
    var result = scheme;
    if (spec.primary case final primary?) {
      final t = tones(primary);
      result = result.copyWith(
        primary: primary,
        onPrimary: t.onPrimary,
        primaryContainer: t.primaryContainer,
        onPrimaryContainer: t.onPrimaryContainer,
      );
    }
    if (spec.secondary case final secondary?) {
      final t = tones(secondary);
      result = result.copyWith(
        secondary: secondary,
        onSecondary: t.onPrimary,
        secondaryContainer: t.primaryContainer,
        onSecondaryContainer: t.onPrimaryContainer,
      );
    }
    if (spec.tertiary case final tertiary?) {
      final t = tones(tertiary);
      result = result.copyWith(
        tertiary: tertiary,
        onTertiary: t.onPrimary,
        tertiaryContainer: t.primaryContainer,
        onTertiaryContainer: t.onPrimaryContainer,
      );
    }
    if (spec.error case final error?) {
      final t = tones(error);
      result = result.copyWith(
        error: error,
        onError: t.onPrimary,
        errorContainer: t.primaryContainer,
        onErrorContainer: t.onPrimaryContainer,
      );
    }
    return result;
  }

  // `fromSeed(surface:)` ersetzt nur `surface`; Karten, Felder und Menüs
  // nutzen die Container-Stufen, die sonst weiter aus dem Seed kämen. Die
  // Stufen werden deshalb als Abtönung der gewählten Fläche nachgebaut.
  static ColorScheme _withSurfaceTones(ColorScheme scheme, Color surface) {
    Color tone(double amount) =>
        Color.alphaBlend(scheme.onSurface.withValues(alpha: amount), surface);
    return scheme.copyWith(
      surface: surface,
      surfaceContainerLowest: tone(0),
      surfaceContainerLow: tone(0.03),
      surfaceContainer: tone(0.06),
      surfaceContainerHigh: tone(0.09),
      surfaceContainerHighest: tone(0.12),
      surfaceDim: tone(0.1),
      surfaceBright: surface,
    );
  }
}

/// Elevationen je Widget-Art; 0 ergibt das flache Standardbild.
class _Elevations {
  const _Elevations({
    required this.card,
    required this.dialog,
    required this.fab,
    required this.sheet,
    required this.menu,
    required this.button,
    required this.nav,
  });

  final double card;
  final double dialog;
  final double fab;
  final double sheet;
  final double menu;
  final double button;
  final double nav;
}
