import 'package:flutter/material.dart';

const pine = Color(0xFF1F4D3A), paper = Color(0xFFF7F5EF), ink = Color(0xFF17201B);
const sage = Color(0xFFDCE6DD), brick = Color(0xFFA63D32);

TextStyle type(double size, [double weight = 400, Color color = ink, String family = 'Figtree']) =>
    TextStyle(fontFamily: family, fontSize: size, color: color, height: 1.35, fontVariations: [FontVariation('wght', weight)]);
TextStyle heading(double size) => type(size, 700, ink, 'Bricolage');

ThemeData appTheme() {
  OutlineInputBorder border(Color c) => OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c, width: 1.5));
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Figtree',
    scaffoldBackgroundColor: paper,
    colorScheme: const ColorScheme.light(primary: pine, secondary: pine, secondaryContainer: sage, surface: paper, onSurface: ink, error: brick),
    textTheme: TextTheme(bodyLarge: type(16), bodyMedium: type(16), titleMedium: type(17, 600)),
    appBarTheme: AppBarTheme(backgroundColor: paper, surfaceTintColor: paper, titleTextStyle: heading(22)),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white, enabledBorder: border(sage), focusedBorder: border(pine), errorBorder: border(brick), focusedErrorBorder: border(brick)),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54), textStyle: type(17, 600), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
  );
}
