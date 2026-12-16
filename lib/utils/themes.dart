import 'package:material_ui/material_ui.dart';

import 'constants.dart';

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: brightness);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    cardTheme: CardThemeData(
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
    ),
  );
}

/// Колір плейсхолдера товару за його "зерном".
Color seedColor(int seed, ColorScheme scheme) {
  const hues = [210.0, 150.0, 20.0, 280.0, 340.0, 45.0];
  final hue = hues[seed % hues.length];
  return HSLColor.fromAHSL(1, hue, 0.45, scheme.brightness == Brightness.dark ? 0.35 : 0.65).toColor();
}
