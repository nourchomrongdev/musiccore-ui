import 'package:flutter/material.dart';

class MusicColorHelper {
  /// Generates a palette of primary & secondary colors for music-reactive UI based on track metadata
  static List<Color> getPalette(Map<String, dynamic>? track, {bool isDark = true}) {
    if (track == null) {
      return isDark
          ? [const Color(0xFF1E1E2C), const Color(0xFF12121D)]
          : [const Color(0xFFF0F4F8), const Color(0xFFE2E8F0)];
    }

    final String seed = '${track['id']}_${track['title']}_${track['artist_name'] ?? track['user']?['username']}';
    final int hash = seed.hashCode.abs();

    final List<List<Color>> darkPalettes = [
      [const Color(0xFF2A0845), const Color(0xFF6441A5)],
      [const Color(0xFF1F1C2C), const Color(0xFF928DAB)],
      [const Color(0xFF0F2027), const Color(0xFF203A43)],
      [const Color(0xFF3A1C71), const Color(0xFFD76D77)],
      [const Color(0xFF1A2980), const Color(0xFF26D0CE)],
      [const Color(0xFF130CB7), const Color(0xFF52E5E7)],
      [const Color(0xFF4B6CB7), const Color(0xFF182848)],
      [const Color(0xFF2C3E50), const Color(0xFF4CA1AF)],
      [const Color(0xFF8A2387), const Color(0xFFE94057)],
      [const Color(0xFF000428), const Color(0xFF004E92)],
      [const Color(0xFF16BFFD), const Color(0xFFCB3066)],
      [const Color(0xFF200122), const Color(0xFF6F0000)],
    ];

    final List<List<Color>> lightPalettes = [
      [const Color(0xFFE0C3FC), const Color(0xFF8EC5FC)],
      [const Color(0xFFFBC2EB), const Color(0xFFA6C1EE)],
      [const Color(0xFFFED6E3), const Color(0xFFA8E063)],
      [const Color(0xFFFFD1FF), const Color(0xFFFAD0C4)],
      [const Color(0xFF84FAB0), const Color(0xFF8FD3F4)],
      [const Color(0xFFA1C4FD), const Color(0xFFC2E9FB)],
      [const Color(0xFFE0C3FC), const Color(0xFF8EC5FC)],
      [const Color(0xFFD4FC79), const Color(0xFF96E6A1)],
    ];

    final palettes = isDark ? darkPalettes : lightPalettes;
    return palettes[hash % palettes.length];
  }

  static Color getDominantColor(Map<String, dynamic>? track, {bool isDark = true}) {
    return getPalette(track, isDark: isDark).first;
  }

  static Color getAccentColor(Map<String, dynamic>? track, {bool isDark = true}) {
    return getPalette(track, isDark: isDark).last;
  }
}
