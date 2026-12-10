import 'package:flutter/material.dart';

import 'services/storage.dart';

/// Candy Pop theme (din) aur Candy Night (raat).
class P {
  static bool get n => settings.night;

  static Color get bg => n ? const Color(0xFF2A1220) : const Color(0xFFFFF0F6);
  static Color get card => n ? const Color(0xFF3A1A2E) : const Color(0xFFFFFFFF);
  static Color get gridBg => n ? const Color(0xFF3A1A2E) : const Color(0xFFFFDEEB);
  static Color get empty => n ? const Color(0xFF4A2340) : const Color(0xFFFCC2D7);
  static Color get ink => n ? const Color(0xFFFFE3EE) : const Color(0xFF5C2A3D);
  static Color get soft => n ? const Color(0xFFD9A3BC) : const Color(0xFF9C4F6E);
  static Color get accent => n ? const Color(0xFFFF5C9E) : const Color(0xFFF03E8C);
  static Color get shade => n ? const Color(0x59000000) : const Color(0x1F5C2A3D);
  static const Color coin = Color(0xFFFAB005);
  static const Color danger = Color(0xFFE03131);
  static const Color goldTint = Color(0xFFFFE8A3);

  /// Block colors. 1-6 candy, 7 stone (bomb phatne ke baad), 8 time bomb, 9 lucky star.
  static const List<Color> block = [
    Color(0x00000000),
    Color(0xFFFF6B6B), // Cherry
    Color(0xFFFCC419), // Lemon
    Color(0xFF51CF66), // Mint
    Color(0xFF339AF0), // Blueberry
    Color(0xFF845EF7), // Grape
    Color(0xFFF06595), // Bubblegum
    Color(0xFFADB5BD), // Stone
    Color(0xFF343A40), // Bomb
    Color(0xFFFFD43B), // Lucky
  ];

  static const List<Color> blockDark = [
    Color(0x00000000),
    Color(0xFFE03E3E),
    Color(0xFFE8A800),
    Color(0xFF2F9E44),
    Color(0xFF1C7ED6),
    Color(0xFF6741D9),
    Color(0xFFC2255C),
    Color(0xFF868E96),
    Color(0xFF000000),
    Color(0xFFF08C00),
  ];

  /// Colorblind mode mein har rang ka apna nishan.
  static const List<String> symbol = ['', '●', '▲', '■', '◆', '✚', '♥', '', '', ''];
}
