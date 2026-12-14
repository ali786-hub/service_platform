import 'package:flutter/material.dart';

/// The 6 palette colors. Everything else is built from these.
class AppColors {
  static const ink = Color(0xFF0A0F14);
  static const tealDeep = Color(0xFF0F3D3E);
  static const tealMid = Color(0xFF2E6F73);
  static const tealLight = Color(0xFF7FB3B8);
  static const beige = Color(0xFFEADCC8);
  static const orange = Color(0xFFC6601F); 
  static const cream = Color(0xFFF8F4EE); // beige, lightened for page background
  static const creamDeep = Color(0xFFF4EDE3);
  static const peachSoft = Color(0x8CEADCC8); // beige at ~55%
  static const peachMid = beige;
  static const muted = Color(0xB30A0F14); // ink at 70%
  static const faint = Color(0x730A0F14); // ink at 45%
  static const stoneBg = Color(0x140A0F14); // ink at 8%
  static const success = tealMid;
  static const successBg = Color(0x337FB3B8);
  static const danger = ink;
  static const dangerBg = Color(0x140A0F14);
}

class AppShadows {
  static const soft = [
    BoxShadow(color: Color(0x140A0F14), blurRadius: 28, spreadRadius: -10, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x0A0A0F14), blurRadius: 6, spreadRadius: -1, offset: Offset(0, 2)),
  ];
  static const glossy = [
    BoxShadow(color: Color(0x66C6601F), blurRadius: 22, spreadRadius: -6, offset: Offset(0, 10)),
  ];
  static const teal = [
    BoxShadow(color: Color(0x6B0F3D3E), blurRadius: 22, spreadRadius: -6, offset: Offset(0, 10)),
  ];
  static const bar = [
    BoxShadow(color: Color(0x140A0F14), blurRadius: 24, spreadRadius: -10, offset: Offset(0, -8)),
  ];
}

// Names kept so no screen needs editing. Orange and teal are now flat, one shade.
class AppGradients {
  static const glossy = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.orange, AppColors.orange],
  );
  static const teal = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.tealDeep, AppColors.tealDeep],
  );
  static const promo = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xB3EADCC8), AppColors.beige],
  );
  static const stage = RadialGradient(
    center: Alignment(0, -0.15),
    radius: 0.9,
    colors: [Colors.white, AppColors.beige],
  );
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.orange,
      surface: AppColors.cream,
    ),
  );
}
