import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

sealed class AppTheme {
  static ThemeData light() {
    final base = FlexThemeData.light(
      scheme: FlexScheme.deepBlue,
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
      scheme: FlexScheme.deepBlue,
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
