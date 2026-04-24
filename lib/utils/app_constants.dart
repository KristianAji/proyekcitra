// lib/utils/app_constants.dart
// ============================================================
// KONSTANTA APLIKASI
// Nilai tetap yang dipakai di banyak tempat
// ============================================================

class AppConstants {
  AppConstants._();

  // ----------------------------------------------------------
  // NAMA & INFO APLIKASI
  // ----------------------------------------------------------
  static const String appName        = 'WallScan';
  static const String appSubtitle    = 'Klasifikasi Kerusakan Dinding';
  static const String appVersion     = '1.0.0';

  // ----------------------------------------------------------
  // NAMA FILE MODEL TFLITE
  // Harus sama persis dengan nama file di assets/models/
  // ----------------------------------------------------------
  static const String modelResNet50       = 'assets/models/resnet50_wall_damage.tflite';
  static const String modelEfficientNetB0 = 'assets/models/efficientnetb0_wall_damage.tflite';

  // ----------------------------------------------------------
  // KONFIGURASI INPUT MODEL
  // Ukuran input yang diharapkan kedua model
  // ----------------------------------------------------------
  static const int inputWidth    = 224;  // piksel
  static const int inputHeight   = 224;  // piksel
  static const int inputChannels = 3;    // RGB

  // ----------------------------------------------------------
  // BATAS KEYAKINAN (CONFIDENCE THRESHOLD)
  // ----------------------------------------------------------
  /// Di bawah ini: tampilkan peringatan "keyakinan rendah"
  static const double reliableThreshold = 0.70; // 70%

  /// Di bawah ini: hasil dianggap tidak valid sama sekali
  static const double minimumThreshold  = 0.40; // 40%

  // ----------------------------------------------------------
  // KONFIGURASI GAMBAR
  // ----------------------------------------------------------
  /// Resolusi maksimum foto yang diambil (untuk performa)
  static const double maxImageDimension = 1024.0;

  /// Kualitas JPEG saat simpan hasil (0-100)
  static const int saveImageQuality = 90;

  // ----------------------------------------------------------
  // KEY SHARED PREFERENCES
  // Kunci untuk menyimpan preferensi pengguna
  // ----------------------------------------------------------
  static const String prefSelectedModel  = 'selected_model';
  static const String prefDetectionCount = 'detection_count';
  static const String prefLastUsed       = 'last_used_date';
}