import 'package:flutter/material.dart';

const Color feirouzPrimary = Color(0xFF0F8B8D);
const Color feirouzDark = Color(0xFF0A5E60);
const Color feirouzLight = Color(0xFFE3F6F5);
const Color feirouzAccent = Color(0xFFF2A65A);

final ThemeData feirouzTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: feirouzPrimary,
    brightness: Brightness.light,
    primary: feirouzPrimary,
    secondary: feirouzAccent,
  ),
  scaffoldBackgroundColor: feirouzLight,
  appBarTheme: const AppBarTheme(
    backgroundColor: feirouzPrimary,
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: feirouzPrimary,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: feirouzPrimary,
      side: const BorderSide(color: feirouzPrimary),
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  cardTheme: CardTheme(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    filled: true,
    fillColor: Colors.white,
  ),
);
