// lib/utils/app_colors.dart
// ============================================================
// KONSTANTA WARNA APLIKASI
// Satu tempat untuk semua warna → mudah diubah konsisten
// ============================================================

import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // Cegah instantiasi

  // ----------------------------------------------------------
  // WARNA UTAMA APLIKASI
  // ----------------------------------------------------------
  /// Warna primer — biru teknologi/profesional
  static const Color primary = Color(0xFF1E6FD9);

  /// Warna sekunder — teal/hijau toska
  static const Color secondary = Color(0xFF0D9488);

  /// Warna latar belakang utama (light mode)
  static const Color background = Color(0xFFF8FAFC);

  /// Warna permukaan kartu (light mode)
  static const Color surface = Color(0xFFFFFFFF);

  // ----------------------------------------------------------
  // WARNA TINGKAT KEPARAHAN KERUSAKAN
  // Digunakan di result_screen dan damage card
  // ----------------------------------------------------------

  /// Tidak ada kerusakan — hijau
  static const Color severityAman = Color(0xFF22C55E);

  /// Retak halus — kuning
  static const Color severityRingan = Color(0xFFEAB308);

  /// Retak sedang — oranye
  static const Color severitySedang = Color(0xFFF97316);

  /// Kerusakan berat — merah
  static const Color severityBerat = Color(0xFFEF4444);

  // ----------------------------------------------------------
  // WARNA TEKS
  // ----------------------------------------------------------
  static const Color textPrimary   = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint      = Color(0xFF94A3B8);

  // ----------------------------------------------------------
  // WARNA BORDER & DIVIDER
  // ----------------------------------------------------------
  static const Color border  = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);

  // ----------------------------------------------------------
  // UTILITAS: Ambil warna sesuai severity string
  // ----------------------------------------------------------
  static Color fromSeverity(String severity) {
    switch (severity) {
      case 'aman':   return severityAman;
      case 'ringan': return severityRingan;
      case 'sedang': return severitySedang;
      case 'berat':  return severityBerat;
      default:       return textSecondary;
    }
  }
}