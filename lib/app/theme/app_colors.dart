import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const navy = Color(0xFF0B1B3F);
  static const navyLight = Color(0xFF1C2E5C);
  static const emerald = Color(0xFF0E9F6E);
  static const emeraldDark = Color(0xFF057A55);
  static const emeraldDeep = Color(0xFF065F46);
  static const emeraldSoft = Color(0xFFE6F6EF);

  static const background = Color(0xFFF5F6F8);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF0F2F5);
  static const border = Color(0xFFE4E7EC);

  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);
  static const textMuted = Color(0xFF94A3B8);

  static const danger = Color(0xFFDC3545);
  static const dangerSoft = Color(0xFFFDECEE);
  static const warning = Color(0xFFD97706);
  static const warningSoft = Color(0xFFFEF3E2);
  static const info = Color(0xFF2563EB);
  static const infoSoft = Color(0xFFE8EFFD);

  static const emeraldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF12A673), emeraldDeep],
  );

  static const navyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navyLight, navy],
  );
}
