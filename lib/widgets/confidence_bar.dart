// lib/widgets/confidence_bar.dart
// ============================================================
// LANGKAH 6B — WIDGET REUSABLE: BAR CONFIDENCE SCORE
//
// Widget ini dapat dipakai di halaman hasil maupun riwayat.
// Menampilkan: label kelas + persentase + progress bar berwarna
// ============================================================

import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../models/classification_result.dart';

class ConfidenceBar extends StatelessWidget {
  final DamageClass damageClass;   // Kelas yang ditampilkan
  final double      score;          // Skor 0.0–1.0
  final bool        isHighlighted;  // Apakah ini kelas terprediksi?

  const ConfidenceBar({
    super.key,
    required this.damageClass,
    required this.score,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final barColor  = damageClass.color;
    final percent   = score.clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Baris Label & Persentase ──────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Label kelas (dengan bintang jika ini kelas teratas)
              Row(
                children: [
                  if (isHighlighted) ...[
                    Icon(Icons.star_rounded, size: 14, color: Colors.amber.shade600),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    damageClass.label,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: isHighlighted
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),

              // Persentase skor
              Text(
                '${(score * 100).toStringAsFixed(1)}%',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isHighlighted
                      ? barColor
                      : Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.5),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // ── Progress Bar ──────────────────────────────────
          LinearPercentIndicator(
            lineHeight: isHighlighted ? 10 : 7,
            percent: percent,
            progressColor: barColor,
            backgroundColor: barColor.withValues(alpha: 0.12),
            barRadius: const Radius.circular(6),
            padding: EdgeInsets.zero,
            animation: true,             // Animasi saat pertama muncul
            animationDuration: 600,
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------
// WIDGET: Kartu info kelas (vertikal, lebih besar)
// Digunakan sebagai header hasil utama
// ----------------------------------------------------------
class DamageResultCard extends StatelessWidget {
  final ClassificationResult result;

  const DamageResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final dc    = result.damageClass;
    final color = dc.color;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Row(
        children: [
          // ── Ikon Severity ────────────────────────────────
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(dc.icon, color: color, size: 30),
          ),
          const SizedBox(width: 16),

          // ── Info Kelas ────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama kelas
                Text(
                  dc.label,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),

                // Label severity
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    dc.severityLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Deskripsi
                Text(
                  dc.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),

                // Bar confidence utama
                ConfidenceBar(
                  damageClass:   dc,
                  score:         result.confidence,
                  isHighlighted: true,
                ),

                // Peringatan jika keyakinan rendah
                if (!result.isReliable)
                  Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          size: 13, color: Colors.orange.shade700),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Keyakinan rendah. Coba foto ulang dengan '
                          'pencahayaan lebih baik.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}