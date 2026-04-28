// lib/models/classification_result.dart
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

// ── Data satu kelas kerusakan ────────────────────────────────
class DamageClass {
  final int    index;
  final String label;
  final String labelEn;
  final String description;
  final String recommendation;
  final String severity;  // aman | ringan | sedang | berat
  final String colorHex;

  const DamageClass({
    required this.index,
    required this.label,
    required this.labelEn,
    required this.description,
    required this.recommendation,
    required this.severity,
    required this.colorHex,
  });

  Color get color  => Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
  Color get light  => AppColors.lightColor(severity);
  Color get border => AppColors.borderColor(severity);

  String get severityLabel {
    switch (severity) {
      case 'aman':   return 'Kondisi Baik';
      case 'ringan': return 'Kerusakan Ringan';
      case 'sedang': return 'Kerusakan Sedang';
      case 'berat':  return 'Kerusakan Berat';
      default:       return 'Tidak Diketahui';
    }
  }

  IconData get icon {
    switch (severity) {
      case 'aman':   return Icons.check_circle_rounded;
      case 'ringan': return Icons.info_rounded;
      case 'sedang': return Icons.warning_rounded;
      case 'berat':  return Icons.dangerous_rounded;
      default:       return Icons.help_rounded;
    }
  }
}

// ── Daftar kelas — SESUAIKAN urutan dengan dataset training ──
const List<DamageClass> kDamageClasses = [
  DamageClass(
    index: 0,
    label: 'Tidak Ada Kerusakan',
    labelEn: 'No Damage',
    description: 'Permukaan dinding dalam kondisi baik. Tidak terdeteksi retakan maupun kerusakan struktural apapun.',
    recommendation: 'Lakukan pemeriksaan rutin setiap 6 bulan sekali untuk memastikan kondisi tetap terjaga.',
    severity: 'aman',
    colorHex: '#16A34A',
  ),
  DamageClass(
    index: 1,
    label: 'Retak Halus',
    labelEn: 'Hairline Crack',
    description: 'Retakan sangat tipis (lebar < 0.2 mm) yang umumnya bersifat kosmetik dan tidak mempengaruhi struktur bangunan.',
    recommendation: 'Aplikasikan cat dinding atau sealant untuk mencegah air masuk. Pantau perkembangannya setiap 3 bulan.',
    severity: 'ringan',
    colorHex: '#CA8A04',
  ),
  DamageClass(
    index: 2,
    label: 'Retak Sedang',
    labelEn: 'Moderate Crack',
    description: 'Retakan terlihat jelas dengan lebar 0.2–1 mm. Berpotensi menjadi jalur masuk air dan perlu diperhatikan.',
    recommendation: 'Segera lakukan perbaikan dengan grout atau mortar. Konsultasikan dengan teknisi jika retakan melebar.',
    severity: 'sedang',
    colorHex: '#EA580C',
  ),
  DamageClass(
    index: 3,
    label: 'Kerusakan Berat',
    labelEn: 'Severe Damage',
    description: 'Retakan lebar (> 1 mm) atau kerusakan struktural yang signifikan. Berisiko terhadap integritas bangunan.',
    recommendation: 'Hubungi insinyur struktural segera. Hindari beban tambahan pada area ini. Tindakan perbaikan darurat diperlukan.',
    severity: 'berat',
    colorHex: '#DC2626',
  ),
];

// ── Hasil klasifikasi ─────────────────────────────────────────
class ClassificationResult {
  final String            id;
  final DamageClass       damageClass;
  final double            confidence;
  final List<double>      allScores;
  final String            modelUsed;
  final int               inferenceTimeMs;
  final DateTime          timestamp;
  final String?           imagePath;
  final String?           locationNote;

  ClassificationResult({
    required this.id,
    required this.damageClass,
    required this.confidence,
    required this.allScores,
    required this.modelUsed,
    required this.inferenceTimeMs,
    required this.timestamp,
    this.imagePath,
    this.locationNote,
  });

  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';
  bool   get isReliable        => confidence >= 0.70;

  Map<String, dynamic> toJson() => {
    'id':             id,
    'classIndex':     damageClass.index,
    'confidence':     confidence,
    'allScores':      allScores,
    'modelUsed':      modelUsed,
    'inferenceTimeMs':inferenceTimeMs,
    'timestamp':      timestamp.toIso8601String(),
    'imagePath':      imagePath,
    'locationNote':   locationNote,
  };

  factory ClassificationResult.fromJson(Map<String, dynamic> j) => ClassificationResult(
    id:             j['id'] as String,
    damageClass:    kDamageClasses[j['classIndex'] as int],
    confidence:     (j['confidence'] as num).toDouble(),
    allScores:      (j['allScores'] as List).map((e) => (e as num).toDouble()).toList(),
    modelUsed:      j['modelUsed'] as String,
    inferenceTimeMs:j['inferenceTimeMs'] as int,
    timestamp:      DateTime.parse(j['timestamp'] as String),
    imagePath:      j['imagePath'] as String?,
    locationNote:   j['locationNote'] as String?,
  );
}

// ── Model enum pilihan CNN ─────────────────────────────────────
enum ModelType { resnet50, efficientnetB0 }

extension ModelTypeExt on ModelType {
  String get displayName => this == ModelType.resnet50 ? 'ResNet-50' : 'EfficientNet-B0';
  String get shortName   => this == ModelType.resnet50 ? 'ResNet-50' : 'EffNet-B0';
  String get assetPath   => this == ModelType.resnet50
      ? 'assets/models/resnet50_wall_damage.tflite'
      : 'assets/models/efficientnetb0_wall_damage.tflite';
}