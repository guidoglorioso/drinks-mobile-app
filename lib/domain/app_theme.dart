import 'package:flutter/material.dart';

final List<Map<String, dynamic>> colors = [
  {'name': 'Black', 'value': Colors.black},
  {'name': 'Red', 'value': Colors.red},
  {'name': 'Blue', 'value': Colors.blue},
  {'name': 'Yellow', 'value': Colors.yellow},
  {'name': 'Green', 'value': Colors.green},
  {'name': 'Pink', 'value': Colors.pink},
  {'name': 'Orange', 'value': Colors.orange},
  {'name': 'Purple', 'value': Colors.purple},
  {'name': 'Grey', 'value': Colors.grey},
];

final List<String> fontFamilies = [
  'Roboto',
  'Arial',
  'Open Sans',
  'Lato',
  'Montserrat',
  'Poppins',
];

class AppTheme {
  int colorIndx;
  int colorIndxText;
  bool isDark;
  String fontFamily;
  double fontSize;

  AppTheme({
    this.colorIndx = 2,
    this.isDark = false,
    this.colorIndxText = 0,
    this.fontFamily = 'Roboto',
    this.fontSize = 16.0,
  });

  ThemeData getThemeData() {
    final Color textColor = colors[colorIndxText]['value'] as Color;
    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorSchemeSeed: colors[colorIndx]["value"] as Color,

      fontFamily: fontFamily, //(ej: 'Roboto', 'Poppins')
      // EL TAMAÑO Y COLOR DE LAS LETRAS
      textTheme: TextTheme(
        displayLarge: TextStyle(fontSize: fontSize * 2.5, color: textColor),
        displayMedium: TextStyle(
          fontSize: fontSize * 2.1,
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
        displaySmall: TextStyle(fontSize: fontSize * 1.85, color: textColor),

        // --- HEADLINE (Títulos grandes de secciones principales) ---
        headlineLarge: TextStyle(fontSize: fontSize * 2.0, color: textColor),
        headlineMedium: TextStyle(fontSize: fontSize * 1.75, color: textColor),
        headlineSmall: TextStyle(fontSize: fontSize * 1.5, color: textColor),

        // --- TITLE (Títulos de AppBars, diálogos y tarjetas) ---
        titleLarge: TextStyle(fontSize: fontSize * 1.35, color: textColor),
        titleMedium: TextStyle(fontSize: fontSize * 1.15, color: textColor),
        titleSmall: TextStyle(fontSize: fontSize * 1.0, color: textColor),

        bodyLarge: TextStyle(
          fontSize: fontSize * 1.1,
          color: textColor,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: fontSize,
          color: textColor,
          height: 1.4,
        ), // El texto normal por defecto
        bodySmall: TextStyle(
          fontSize: fontSize * 0.85,
          color: textColor,
          height: 1.3,
        ),
        labelLarge: TextStyle(fontSize: fontSize * 0.9, color: textColor),
        labelMedium: TextStyle(fontSize: fontSize * 0.75, color: textColor),
        labelSmall: TextStyle(fontSize: fontSize * 0.65, color: textColor),
      ),
    );
  }

  Color get colorBackGround {
    return colors[colorIndx]['value'] as Color;
  }

  AppTheme copyWith({
    int? colorIndx,
    bool? isDark,
    int? colorIndxText,
    String? fontFamily,
    double? fontSize,
  }) {
    return AppTheme(
      colorIndx: colorIndx ?? this.colorIndx,
      isDark: isDark ?? this.isDark,
      colorIndxText: colorIndxText ?? this.colorIndxText,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
    );
  }

  Color get currentTextColor {
    return colors[colorIndxText]['value'] as Color;
  }

  Color get currentBackgroundColor {
    return colors[colorIndx]['value'] as Color;
  }
}
