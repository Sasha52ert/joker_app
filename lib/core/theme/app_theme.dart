import 'package:flutter/material.dart';

const kTableGreen = Color(0xFF1E3A2F);
const kGold = Color(0xFFF5D76E);

final appTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: kTableGreen,
  colorScheme: const ColorScheme.dark(primary: kGold, surface: kTableGreen),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(
        fontSize: 28, fontWeight: FontWeight.bold, color: kGold),
    bodyLarge: TextStyle(fontSize: 16, color: Colors.white),
  ),
);