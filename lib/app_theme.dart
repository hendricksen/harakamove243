import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

sealed class AppTheme {
  static const _turquoise = Color(0xFF14B8A6);
  static const _turquoiseDark = Color(0xFF0F766E);
  static const _red = Color(0xFFEF4444);

  static const _scheme = FlexSchemeColor(
    primary: _turquoise,
    primaryContainer: Color(0xFFBFF3EC),
    secondary: _red,
    secondaryContainer: Color(0xFFFED7D7),
    tertiary: Color(0xFF10B981),
    tertiaryContainer: Color(0xFFD1FAE5),
  );

  static const _schemeDark = FlexSchemeColor(
    primary: _turquoiseDark,
    primaryContainer: Color(0xFF115E59),
    secondary: Color(0xFFF87171),
    secondaryContainer: Color(0xFF7F1D1D),
    tertiary: Color(0xFF34D399),
    tertiaryContainer: Color(0xFF064E3B),
  );

  static ThemeData light() {
    final base = FlexThemeData.light(
      colors: _scheme,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurfaces,
      blendLevel: 12,
      subThemesData: const FlexSubThemesData(
        blendOnLevel: 14,
        blendOnColors: true,
        useMaterial3Typography: true,
        adaptiveRadius: FlexAdaptive.all(),
        defaultRadius: 18,
        inputDecoratorRadius: 16,
        cardRadius: 22,
        bottomNavigationBarElevation: 0,
        navigationBarIndicatorRadius: 18,
      ),
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      useMaterial3: true,
      fontFamily: 'Roboto',
    );

    return base.copyWith(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      cardTheme: base.cardTheme.copyWith(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),
    );
  }

  static ThemeData dark() {
    final base = FlexThemeData.dark(
      colors: _schemeDark,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurfaces,
      blendLevel: 18,
      subThemesData: const FlexSubThemesData(
        blendOnLevel: 18,
        blendOnColors: true,
        useMaterial3Typography: true,
        adaptiveRadius: FlexAdaptive.all(),
        defaultRadius: 18,
        inputDecoratorRadius: 16,
        cardRadius: 22,
        bottomNavigationBarElevation: 0,
        navigationBarIndicatorRadius: 18,
      ),
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      useMaterial3: true,
      fontFamily: 'Roboto',
    );

    return base.copyWith(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      cardTheme: base.cardTheme.copyWith(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),
    );
  }
}
