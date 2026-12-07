import 'package:flutter/material.dart';

/// Palet warna modern WARDIS yang dirancang sesuai standar kontras WCAG 2.1 AA/AAA
/// untuk mendukung keterbacaan bagi pengguna Low Vision dan tampilan inklusif modern.
class AppColors {
  AppColors._();

  // Brand Primary: Deep Ocean Teal (Kontras dgn putih = 5.47:1 AA; Dark = 7.58:1 AAA)
  static const Color primary = Color(0xFF0F766E);
  static const Color primaryDark = Color(0xFF115E59);
  static const Color primarySoft = Color(0xFFF0FDFA);
  static const Color primaryBorder = Color(0xFF99F6E4);

  // Brand Secondary / Voice Accent: Electric Indigo (Kontras dgn putih = 7.90:1 AAA)
  static const Color accent = Color(0xFF4338CA);
  static const Color accentDark = Color(0xFF3730A3);
  static const Color accentSoft = Color(0xFFEEF2FF);
  static const Color accentBorder = Color(0xFFC7D2FE);

  // Semantic Status: Success / Terverifikasi (Kontras dgn putih = 5.48:1 AA)
  static const Color success = Color(0xFF047857);
  static const Color successDark = Color(0xFF065F46);
  static const Color successSoft = Color(0xFFECFDF5);
  static const Color successBorder = Color(0xFFA7F3D0);

  // Semantic Status: Warning / Penjual / Pending (Kontras dgn putih = 5.02:1 AA)
  static const Color warning = Color(0xFFB45309);
  static const Color warningDark = Color(0xFF92400E);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color warningBorder = Color(0xFFFDE68A);

  // Semantic Status: Danger / Rekam Suara Aktif (Kontras dgn putih = 6.47:1 AA+)
  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerDark = Color(0xFF991B1B);
  static const Color dangerSoft = Color(0xFFFEF2F2);
  static const Color dangerBorder = Color(0xFFFECACA);

  // Surfaces & Borders
  static const Color background = Color(0xFFF4F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);

  // Typography (Minimal 4.76:1 pada latar putih)
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);

  // Gradients modern siap pakai
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryDark, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentDark, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
