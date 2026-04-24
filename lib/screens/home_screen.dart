import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
//import '../utils/app_constants.dart'; // Opsional, hapus jika tidak ada

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wall Damage Classifier'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Teks Sambutan & Instruksi ──────────────────────────────
            const Text(
              'Deteksi Kerusakan',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ambil foto dinding atau pilih dari galeri untuk mulai menganalisis tingkat kerusakannya secara otomatis.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            // ── Area Placeholder Gambar (Kotak Tengah) ─────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  // Memberikan latar belakang biru sangat pudar
                  color: AppColors.primary.withValues(alpha: 0.05), 
                  borderRadius: BorderRadius.circular(24),
                  // Memberikan garis tepi tipis
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2), 
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Ikon pencarian gambar
                    Icon(
                      Icons.image_search_rounded,
                      size: 80,
                      color: AppColors.primary.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Belum ada gambar',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Foto yang diunggah akan tampil di sini',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // ── Tombol Aksi (Kamera & Galeri) ──────────────────────────
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      // TODO: Panggil fungsi kamera
                    },
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: const Text('Kamera'),
                  ),
                ),
                const SizedBox(width: 16), // Jarak antar tombol
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Panggil fungsi galeri
                    },
                    icon: const Icon(Icons.photo_library_rounded),
                    label: const Text('Galeri'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16), // Jarak aman dari bawah layar
          ],
        ),
      ),
    );
  }
}