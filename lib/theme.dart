import 'package:flutter/material.dart';

const kBg = Color(0xFF121212);
const kCard = Color(0xFF1E1E1E);
const kAccent = Color(0xFFE5A00D);
const kMuted = Color(0xFFA3A3A3);

ThemeData appTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: kBg,
      colorScheme: const ColorScheme.dark(primary: kAccent, surface: kCard),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: kCard,
        selectedItemColor: kAccent,
        unselectedItemColor: kMuted,
        type: BottomNavigationBarType.fixed,
      ),
    );
