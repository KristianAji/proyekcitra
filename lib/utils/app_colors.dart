// lib/utils/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Warna Primer ──────────────────────────────────────────
  static const Color primary        = Color(0xFF2563EB);
  static const Color primaryLight   = Color(0xFFEFF6FF);
  static const Color primaryDark    = Color(0xFF1D4ED8);

  static const Color secondary      = Color(0xFF0F766E);
  static const Color secondaryLight = Color(0xFFF0FDFA);

  // ── Background ────────────────────────────────────────────
  static const Color bgPage    = Color(0xFFF8FAFC);
  static const Color bgCard    = Color(0xFFFFFFFF);
  static const Color bgMuted   = Color(0xFFF1F5F9);

  // ── Teks ──────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint      = Color(0xFF94A3B8);

  // ── Border ────────────────────────────────────────────────
  static const Color border      = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);

  // ── Severity Kerusakan ────────────────────────────────────
  static const Color aman          = Color(0xFF16A34A);
  static const Color amanLight     = Color(0xFFF0FDF4);
  static const Color amanBorder    = Color(0xFFBBF7D0);

  static const Color ringan        = Color(0xFFCA8A04);
  static const Color ringanLight   = Color(0xFFFEFCE8);
  static const Color ringanBorder  = Color(0xFFFEF08A);

  static const Color sedang        = Color(0xFFEA580C);
  static const Color sedangLight   = Color(0xFFFFF7ED);
  static const Color sedangBorder  = Color(0xFFFED7AA);

  static const Color berat         = Color(0xFFDC2626);
  static const Color beratLight    = Color(0xFFFEF2F2);
  static const Color beratBorder   = Color(0xFFFECACA);

  // ── Fungsi: Ambil warna berdasarkan severity ──────────────
  static Color mainColor(String severity) {
    switch (severity) {
      case 'aman':   return aman;
      case 'ringan': return ringan;
      case 'sedang': return sedang;
      case 'berat':  return berat;
      default:       return textSecondary;
    }
  }

  static Color lightColor(String severity) {
    switch (severity) {
      case 'aman':   return amanLight;
      case 'ringan': return ringanLight;
      case 'sedang': return sedangLight;
      case 'berat':  return beratLight;
      default:       return bgMuted;
    }
  }

  static Color borderColor(String severity) {
    switch (severity) {
      case 'aman':   return amanBorder;
      case 'ringan': return ringanBorder;
      case 'sedang': return sedangBorder;
      case 'berat':  return beratBorder;
      default:       return border;
    }
  }
}