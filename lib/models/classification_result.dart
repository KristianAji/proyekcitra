// lib/models/classification_result.dart
// ============================================================
// LANGKAH 6A — MODEL DATA
//
// Mendefinisikan:
// 1. DamageClass  — data tiap kelas kerusakan
// 2. kDamageClasses — daftar semua kelas (sesuaikan dengan dataset)
// 3. ClassificationResult — hasil prediksi dari model
// ============================================================

import 'package:flutter/material.dart';
//import '../utils/app_colors.dart';

// ----------------------------------------------------------
// DATA SATU KELAS KERUSAKAN
// ----------------------------------------------------------
class DamageClass {
  final int    index;       // Urutan kelas (harus sama dengan model)
  final String label;       // Nama tampil (Bahasa Indonesia)
  final String labelEn;     // Nama dalam Bahasa Inggris
  final String description; // Deskripsi singkat untuk pengguna
  final String severity;    // 'aman' | 'ringan' | 'sedang' | 'berat'
  final String colorHex;    // Warna hex untuk UI

  const DamageClass({
    required this.index,
    required this.label,
    required this.labelEn,
    required this.description,
    required this.severity,
    required this.colorHex,
  });

  /// Warna Flutter dari colorHex
  Color get color => Color(int.parse(colorHex.replaceFirst('#', '0xFF')));

  /// Icon sesuai tingkat keparahan
  IconData get icon {
    switch (severity) {
      case 'aman':   return Icons.check_circle_rounded;
      case 'ringan': return Icons.info_rounded;
      case 'sedang': return Icons.warning_rounded;
      case 'berat':  return Icons.dangerous_rounded;
      default:       return Icons.help_rounded;
    }
  }

  /// Label severity yang lebih ramah ditampilkan
  String get severityLabel {
    switch (severity) {
      case 'aman':   return 'Kondisi Baik';
      case 'ringan': return 'Kerusakan Ringan';
      case 'sedang': return 'Kerusakan Sedang';
      case 'berat':  return 'Kerusakan Berat';
      default:       return 'Tidak Diketahui';
    }
  }
}

// ----------------------------------------------------------
// DAFTAR KELAS KERUSAKAN
//
// ⚠️ PENTING: Urutan index di sini harus 100% sama
//    dengan urutan kelas saat training model CNN.
//    Cek di kode training: class_names atau class_to_idx
// ----------------------------------------------------------
const List<DamageClass> kDamageClasses = [
  DamageClass(
    index: 0,
    label: 'Tidak Ada Kerusakan',
    labelEn: 'No Damage',
    description:
        'Permukaan dinding dalam kondisi baik. '
        'Tidak terdeteksi retakan atau kerusakan struktural.',
    severity: 'aman',
    colorHex: '#22C55E',
  ),
  DamageClass(
    index: 1,
    label: 'Retak Halus',
    labelEn: 'Hairline Crack',
    description:
        'Retakan sangat tipis (lebar < 0.2 mm). '
        'Umumnya bersifat kosmetik, bukan struktural.',
    severity: 'ringan',
    colorHex: '#EAB308',
  ),
  DamageClass(
    index: 2,
    label: 'Retak Sedang',
    labelEn: 'Moderate Crack',
    description:
        'Retakan terlihat jelas (0.2–1 mm). '
        'Perlu pemantauan berkala dan penanganan preventif.',
    severity: 'sedang',
    colorHex: '#F97316',
  ),
  DamageClass(
    index: 3,
    label: 'Kerusakan Berat',
    labelEn: 'Severe Damage',
    description:
        'Retakan lebar (> 1 mm) atau kerusakan struktural signifikan. '
        'Diperlukan tindakan perbaikan segera.',
    severity: 'berat',
    colorHex: '#EF4444',
  ),
];

// ----------------------------------------------------------
// HASIL KLASIFIKASI DARI MODEL
// ----------------------------------------------------------
class ClassificationResult {
  final DamageClass  damageClass;      // Kelas dengan skor tertinggi
  final double       confidence;        // Skor keyakinan (0.0–1.0)
  final List<double> allScores;         // Semua skor softmax
  final String       modelUsed;         // Nama model ('ResNet-50' dll)
  final int          inferenceTimeMs;   // Durasi inferensi (milidetik)
  final DateTime     timestamp;         // Waktu deteksi

  ClassificationResult({
    required this.damageClass,
    required this.confidence,
    required this.allScores,
    required this.modelUsed,
    required this.inferenceTimeMs,
    required this.timestamp,
  });

  /// Confidence dalam format persentase: "87.3%"
  String get confidencePercent =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  /// Apakah prediksi dianggap dapat dipercaya (≥ 70%)
  bool get isReliable => confidence >= 0.70;

  /// Konversi ke Map untuk disimpan ke SharedPreferences (JSON)
  Map<String, dynamic> toJson() => {
        'classIndex':      damageClass.index,
        'classLabel':      damageClass.label,
        'confidence':      confidence,
        'allScores':       allScores,
        'modelUsed':       modelUsed,
        'inferenceTimeMs': inferenceTimeMs,
        'timestamp':       timestamp.toIso8601String(),
      };

  /// Buat ClassificationResult dari Map (saat baca riwayat)
  factory ClassificationResult.fromJson(Map<String, dynamic> json) {
    final classIndex = json['classIndex'] as int;
    return ClassificationResult(
      damageClass:     kDamageClasses[classIndex],
      confidence:      (json['confidence'] as num).toDouble(),
      allScores:       (json['allScores'] as List)
                           .map((e) => (e as num).toDouble())
                           .toList(),
      modelUsed:       json['modelUsed'] as String,
      inferenceTimeMs: json['inferenceTimeMs'] as int,
      timestamp:       DateTime.parse(json['timestamp'] as String),
    );
  }
}