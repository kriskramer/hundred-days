import 'package:flutter/material.dart';

import '../engine/models.dart';

abstract final class AppColors {
  static const ink = Color(0xFF1A1208);
  static const inkLight = Color(0xFF2D1F0A);
  static const parchment = Color(0xFFF5EAD6);
  static const parchDark = Color(0xFFE8D5B0);
  static const parchDeep = Color(0xFFD4B880);
  static const line = Color(0xFFC8B89A);
  static const blood = Color(0xFF8B1A1A);
  static const bloodLight = Color(0xFFC94040);
  static const gold = Color(0xFFB8860B);
  static const goldLight = Color(0xFFD4A017);
  static const mist = Color(0xFF6B7C6E);
  static const mistLight = Color(0xFFA0B8AA);
  /// Darker mist for secondary text drawn over a backdrop image.
  static const mistDark = Color(0xFF3F4D43);
  static const green = Color(0xFF4A8A5A);
  static const greenDeep = Color(0xFF3D6B4A);
  static const danger = Color(0xFFFF8080);
  static const inkBorder = Color(0xFF3A2E1C);

  static Color meter(double pct) {
    if (pct >= 0.75) return const Color(0xFF4A9E6B);
    if (pct >= 0.50) return const Color(0xFFC8A020);
    if (pct >= 0.25) return const Color(0xFFC86A20);
    return const Color(0xFFB83030);
  }

  static IconData category(ItemCategory c) => switch (c) {
    ItemCategory.consumable => Icons.science_outlined,
    ItemCategory.weapon => Icons.gavel,
    ItemCategory.armor => Icons.shield_outlined,
    ItemCategory.gear => Icons.backpack_outlined,
    ItemCategory.trinket => Icons.auto_awesome,
    ItemCategory.questItem => Icons.vpn_key_outlined,
  };

  static Color archetype(CompanionArchetype a) => switch (a) {
    CompanionArchetype.warrior => const Color(0xFF8B1A1A),
    CompanionArchetype.scout => const Color(0xFF3D6B4A),
    CompanionArchetype.healer => const Color(0xFF2E6B8B),
    CompanionArchetype.rogue => const Color(0xFF4A3D6B),
    CompanionArchetype.sage => const Color(0xFF7C6B2E),
    CompanionArchetype.bard => const Color(0xFF7C3D6B),
    CompanionArchetype.mercenary => const Color(0xFF5C4A3D),
    CompanionArchetype.animal => const Color(0xFF4A6B3D),
  };
}

/// Display face (Cinzel) and body face (Crimson Text).
abstract final class AppText {
  static TextStyle display(
    double size, {
    Color color = AppColors.ink,
    bool bold = false,
    double spacing = 0.5,
    double? height,
  }) => TextStyle(
    fontFamily: 'Cinzel',
    fontSize: size,
    color: color,
    fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
    letterSpacing: spacing,
    height: height,
  );

  static TextStyle body(
    double size, {
    Color color = AppColors.ink,
    bool bold = false,
    bool italic = false,
    double height = 1.45,
  }) => TextStyle(
    fontFamily: 'CrimsonText',
    fontSize: size,
    color: color,
    fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    height: height,
  );
}

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'CrimsonText',
  scaffoldBackgroundColor: AppColors.parchment,
  colorScheme: const ColorScheme.light(
    primary: AppColors.gold,
    onPrimary: AppColors.ink,
    secondary: AppColors.blood,
    onSecondary: AppColors.parchment,
    surface: AppColors.parchment,
    onSurface: AppColors.ink,
    error: AppColors.blood,
  ),
  splashFactory: InkRipple.splashFactory,
);
