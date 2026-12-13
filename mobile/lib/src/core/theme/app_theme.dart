import 'package:flutter/material.dart';

/// Semantic color tokens uniting both team design tastes under one Material 3
/// system:
/// - [TasklyTheme.darkTheme]: Hamna's Obsidian / Deep Teal / Terracotta palette
///   (#0A0F14, #0F3D3E, #2E6F73, #7FB3B8, #EADCC8, #C6601F).
/// - [TasklyTheme.lightTheme]: Ali's Sapphire / Scooter Teal / Alabaster palette
///   (#063154, #2F9D94, #025F67, #F7F6F2, #BCC5CC).
@immutable
class TasklyColors extends ThemeExtension<TasklyColors> {
  const TasklyColors({
    required this.scaffoldBg,
    required this.headerBg,
    required this.headerFg,
    required this.cardBg,
    required this.cardBorder,
    required this.primaryAction,
    required this.primaryActionFg,
    required this.secondarySurface,
    required this.accentTeal,
    required this.textPrimary,
    required this.textSecondary,
    required this.infoBg,
    required this.infoBorder,
    required this.navBg,
    required this.navActive,
    required this.navInactive,
    required this.danger,
    required this.dangerBg,
    required this.warning,
    required this.starGold,
  });

  final Color scaffoldBg;
  final Color headerBg;
  final Color headerFg;
  final Color cardBg;
  final Color cardBorder;
  final Color primaryAction;
  final Color primaryActionFg;
  final Color secondarySurface;
  final Color accentTeal;
  final Color textPrimary;
  final Color textSecondary;
  final Color infoBg;
  final Color infoBorder;
  final Color navBg;
  final Color navActive;
  final Color navInactive;
  final Color danger;
  final Color dangerBg;
  final Color warning;
  final Color starGold;

  /// Hamna's Dark Obsidian + Deep Teal + Burnt Terracotta palette (Screens 01-08)
  static const TasklyColors dark = TasklyColors(
    scaffoldBg: Color(0xFF0A0F14),
    headerBg: Color(0xFF0A0F14),
    headerFg: Color(0xFFEADCC8),
    cardBg: Color(0xFF0F3D3E),
    cardBorder: Color(0xFF2E6F73),
    primaryAction: Color(0xFFC6601F),
    primaryActionFg: Color(0xFFFFFFFF),
    secondarySurface: Color(0xFF2E6F73),
    accentTeal: Color(0xFF7FB3B8),
    textPrimary: Color(0xFFEADCC8),
    textSecondary: Color(0xFF7FB3B8),
    infoBg: Color(0xFF132D31),
    infoBorder: Color(0xFF2E6F73),
    navBg: Color(0xFF0F3D3E),
    navActive: Color(0xFFC6601F),
    navInactive: Color(0xFF7FB3B8),
    danger: Color(0xFFE57373),
    dangerBg: Color(0xFF2B1619),
    warning: Color(0xFFF5A623),
    starGold: Color(0xFFF5A623),
  );

  /// Ali's Light Sapphire + Scooter Teal + Alabaster palette (Screens 17-22)
  static const TasklyColors light = TasklyColors(
    scaffoldBg: Color(0xFFF7F6F2),
    headerBg: Color(0xFF063154),
    headerFg: Color(0xFFFFFFFF),
    cardBg: Color(0xFFFFFFFF),
    cardBorder: Color(0xFFD5DDE3),
    primaryAction: Color(0xFF2F9D94),
    primaryActionFg: Color(0xFFFFFFFF),
    secondarySurface: Color(0xFF025F67),
    accentTeal: Color(0xFF2F9D94),
    textPrimary: Color(0xFF063154),
    textSecondary: Color(0xFF5A6B7A),
    infoBg: Color(0xFFE8F5F4),
    infoBorder: Color(0xFFB7DFDC),
    navBg: Color(0xFF063154),
    navActive: Color(0xFF2F9D94),
    navInactive: Color(0xFFBCC5CC),
    danger: Color(0xFFD94F4F),
    dangerBg: Color(0xFFFDECEC),
    warning: Color(0xFFE09F1F),
    starGold: Color(0xFFF5A623),
  );

  static TasklyColors of(BuildContext context) {
    return Theme.of(context).extension<TasklyColors>() ?? TasklyColors.light;
  }

  @override
  TasklyColors copyWith({
    Color? scaffoldBg,
    Color? headerBg,
    Color? headerFg,
    Color? cardBg,
    Color? cardBorder,
    Color? primaryAction,
    Color? primaryActionFg,
    Color? secondarySurface,
    Color? accentTeal,
    Color? textPrimary,
    Color? textSecondary,
    Color? infoBg,
    Color? infoBorder,
    Color? navBg,
    Color? navActive,
    Color? navInactive,
    Color? danger,
    Color? dangerBg,
    Color? warning,
    Color? starGold,
  }) {
    return TasklyColors(
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      headerBg: headerBg ?? this.headerBg,
      headerFg: headerFg ?? this.headerFg,
      cardBg: cardBg ?? this.cardBg,
      cardBorder: cardBorder ?? this.cardBorder,
      primaryAction: primaryAction ?? this.primaryAction,
      primaryActionFg: primaryActionFg ?? this.primaryActionFg,
      secondarySurface: secondarySurface ?? this.secondarySurface,
      accentTeal: accentTeal ?? this.accentTeal,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      infoBg: infoBg ?? this.infoBg,
      infoBorder: infoBorder ?? this.infoBorder,
      navBg: navBg ?? this.navBg,
      navActive: navActive ?? this.navActive,
      navInactive: navInactive ?? this.navInactive,
      danger: danger ?? this.danger,
      dangerBg: dangerBg ?? this.dangerBg,
      warning: warning ?? this.warning,
      starGold: starGold ?? this.starGold,
    );
  }

  @override
  TasklyColors lerp(ThemeExtension<TasklyColors>? other, double t) {
    if (other is! TasklyColors) return this;
    return TasklyColors(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      headerBg: Color.lerp(headerBg, other.headerBg, t)!,
      headerFg: Color.lerp(headerFg, other.headerFg, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      primaryAction: Color.lerp(primaryAction, other.primaryAction, t)!,
      primaryActionFg: Color.lerp(primaryActionFg, other.primaryActionFg, t)!,
      secondarySurface: Color.lerp(secondarySurface, other.secondarySurface, t)!,
      accentTeal: Color.lerp(accentTeal, other.accentTeal, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      infoBorder: Color.lerp(infoBorder, other.infoBorder, t)!,
      navBg: Color.lerp(navBg, other.navBg, t)!,
      navActive: Color.lerp(navActive, other.navActive, t)!,
      navInactive: Color.lerp(navInactive, other.navInactive, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      starGold: Color.lerp(starGold, other.starGold, t)!,
    );
  }
}

class TasklyTheme {
  static ThemeData get lightTheme => _build(Brightness.light, TasklyColors.light);
  static ThemeData get darkTheme => _build(Brightness.dark, TasklyColors.dark);

  static ThemeData _build(Brightness brightness, TasklyColors c) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.scaffoldBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.primaryAction,
        brightness: brightness,
        primary: c.primaryAction,
        secondary: c.secondarySurface,
        surface: c.cardBg,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.headerBg,
        foregroundColor: c.headerFg,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: c.headerFg,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.cardBg,
        elevation: brightness == Brightness.light ? 1.5 : 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.cardBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.cardBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.primaryAction, width: 1.6),
        ),
      ),
      extensions: [c],
    );
  }
}
