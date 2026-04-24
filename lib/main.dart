// lib/main.dart
// ============================================================
// LANGKAH 5 — ENTRY POINT & TEMA APLIKASI
//
// Ini adalah file pertama yang dieksekusi Flutter.
// Tugas: setup tema, orientasi, lalu render HomeScreen.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'utils/app_colors.dart';
import 'utils/app_constants.dart';

// ----------------------------------------------------------
// FUNGSI MAIN — Entry point program Dart/Flutter
// ----------------------------------------------------------
void main() {
  // Pastikan Flutter engine sudah siap sebelum melakukan
  // setup (orientasi, preferensi, dll)
  WidgetsFlutterBinding.ensureInitialized();

  // Paksa orientasi portrait saja
  // (lebih nyaman untuk memotret dinding)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Atur warna status bar agar transparan (efek edge-to-edge)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Jalankan aplikasi Flutter
  runApp(const WallScanApp());
}

// ----------------------------------------------------------
// ROOT WIDGET APLIKASI
// StatelessWidget karena tidak punya state sendiri
// ----------------------------------------------------------
class WallScanApp extends StatelessWidget {
  const WallScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // ── Info Aplikasi ──────────────────────────────────────
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false, // Hilangkan banner "DEBUG"

      // ── Tema ──────────────────────────────────────────────
      theme: _buildLightTheme(),       // Tema terang
      darkTheme: _buildDarkTheme(),    // Tema gelap
      themeMode: ThemeMode.system,     // Ikuti pengaturan sistem

      // ── Halaman Awal ───────────────────────────────────────
      home: const HomeScreen(),
    );
  }

  // ----------------------------------------------------------
  // TEMA TERANG (LIGHT MODE)
  // ----------------------------------------------------------
  ThemeData _buildLightTheme() {
    // ColorScheme.fromSeed: Flutter otomatis generate palet
    // warna yang harmonis dari satu seed color
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true, // Gunakan Material Design 3 (terbaru)

      // ── Scaffold ────────────────────────────────────────────
      scaffoldBackgroundColor: AppColors.background,

      // ── AppBar ──────────────────────────────────────────────
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent, // AppBar transparan
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,           // Tidak berubah saat scroll
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),

      // ── Card ─────────────────────────────────────────────────
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),

      // ── Tombol Utama (FilledButton) ──────────────────────────
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52), // Full width, tinggi 52
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ── Tombol Outline (OutlinedButton) ──────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ── Input Teks ───────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),

      // ── Divider ──────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),

      // ── SnackBar ─────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ----------------------------------------------------------
  // TEMA GELAP (DARK MODE)
  // ----------------------------------------------------------
  ThemeData _buildDarkTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}