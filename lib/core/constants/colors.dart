import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand colors from demo.html
  static const Color gold = Color(0xFFD4AF37);
  static const Color gold2 = Color(0xFFF5D77A);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color silver2 = Color(0xFFE8E8E8);

  // Background
  static const Color bg = Color(0xFF0B0B0B);
  static const Color surface = Color(0xFF161616);
  static const Color surface2 = Color(0xFF1E1E1E);

  // Status
  static const Color green = Color(0xFF00C853);
  static const Color red = Color(0xFFFF3B30);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0x66FFFFFF);   // rgba(255,255,255,0.4)
  static const Color textHint = Color(0x4DFFFFFF);   // rgba(255,255,255,0.3)

  // Glass
  static const Color glassBg = Color(0x0AFFFFFF);    // rgba(255,255,255,0.04)
  static const Color glassBorder = Color(0x14FFFFFF); // rgba(255,255,255,0.08)
  static const Color glassGoldBg = Color(0x0FD4AF37); // rgba(212,175,55,0.06)
  static const Color glassGoldBorder = Color(0x33D4AF37); // rgba(212,175,55,0.2)

  // Gradients
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gold, gold2],
  );
  static const LinearGradient silverGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8E8E8E), silver],
  );
  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00C853), Color(0xFF69F0AE)],
  );
  static const LinearGradient goldCardBg = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2a1f00), Color(0xFF3d2d00)],
  );
  static const LinearGradient silverCardBg = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1a1a1a), Color(0xFF2a2a2a)],
  );

  // Bottom nav
  static const Color navBg = Color(0xF2121212); // rgba(18,18,18,0.95)
  static const Color navActive = Color(0x1FD4AF37); // rgba(212,175,55,0.12)

  // Price card gold bg
  static const Color goldCardBorder = Color(0x40D4AF37);
  static const Color silverCardBorder = Color(0x33C0C0C0);
}
