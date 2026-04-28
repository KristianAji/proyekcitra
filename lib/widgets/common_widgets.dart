// lib/widgets/common_widgets.dart
// ── Kumpulan widget reusable yang dipakai di banyak halaman ──

import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../models/classification_result.dart';
import '../utils/app_colors.dart';

// ══════════════════════════════════════════════════════════════
// WsCard — kartu bertepi rounded + border halus
// ══════════════════════════════════════════════════════════════
class WsCard extends StatelessWidget {
  final Widget  child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback?        onTap;
  final Color?               borderColor;

  const WsCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? AppColors.border),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(
      onTap: onTap,
      child: card,
    );
  }
}

// ══════════════════════════════════════════════════════════════
// SeverityBadge — pill berwarna untuk tingkat keparahan
// ══════════════════════════════════════════════════════════════
class SeverityBadge extends StatelessWidget {
  final String severity;
  final String? overrideLabel;
  final bool small;

  const SeverityBadge({
    super.key,
    required this.severity,
    this.overrideLabel,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.mainColor(severity);
    final light = AppColors.lightColor(severity);
    final label = overrideLabel ?? _label(severity);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 10,
        vertical:   small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: light,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor(severity)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize:   small ? 10 : 12,
          fontWeight: FontWeight.w700,
          color:      color,
        ),
      ),
    );
  }

  String _label(String s) {
    switch (s) {
      case 'aman':   return 'Aman';
      case 'ringan': return 'Ringan';
      case 'sedang': return 'Sedang';
      case 'berat':  return 'Berat';
      default:       return 'Unknown';
    }
  }
}

// ══════════════════════════════════════════════════════════════
// ConfidenceBar — baris label + progress bar animasi
// ══════════════════════════════════════════════════════════════
class ConfidenceBar extends StatelessWidget {
  final DamageClass damageClass;
  final double      score;
  final bool        highlighted;

  const ConfidenceBar({
    super.key,
    required this.damageClass,
    required this.score,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final pct = score.clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (highlighted) ...[
                    Icon(Icons.star_rounded, size: 13, color: Colors.amber.shade600),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    damageClass.label,
                    style: TextStyle(
                      fontSize:   13,
                      fontWeight: highlighted ? FontWeight.w700 : FontWeight.w400,
                      color:      AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                '${(score * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize:   12,
                  fontWeight: FontWeight.w700,
                  color:      highlighted ? damageClass.color : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          LinearPercentIndicator(
            lineHeight:        highlighted ? 9 : 6,
            percent:           pct,
            progressColor:     damageClass.color,
            backgroundColor:   damageClass.color.withOpacity(0.12),
            barRadius:         const Radius.circular(6),
            padding:           EdgeInsets.zero,
            animation:         true,
            animationDuration: 700,
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// ModelToggle — tombol pilih model CNN
// ══════════════════════════════════════════════════════════════
class ModelToggle extends StatelessWidget {
  final ModelType selected;
  final ValueChanged<ModelType> onChanged;

  const ModelToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.bgMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: ModelType.values.map((m) {
          final active = m == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(m),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: active ? AppColors.bgCard : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: active
                      ? Border.all(color: AppColors.border)
                      : null,
                ),
                child: Column(
                  children: [
                    Text(
                      m.displayName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize:   13,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                        color: active ? AppColors.primary : AppColors.textSecondary,
                      ),
                    ),
                    if (active)
                      Container(
                        margin: const EdgeInsets.only(top: 3),
                        width: 16,
                        height: 2,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// StatChip — kotak statistik kecil (angka + label)
// ══════════════════════════════════════════════════════════════
class StatChip extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const StatChip({
    super.key,
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.bgMuted,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize:   22,
                fontWeight: FontWeight.w700,
                color:      valueColor ?? AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// SectionHeader — judul seksi + link opsional
// ══════════════════════════════════════════════════════════════
class SectionHeader extends StatelessWidget {
  final String    title;
  final String?   action;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
            style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
            )),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(action!,
                style: const TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// EmptyState — tampilan ketika data kosong
// ══════════════════════════════════════════════════════════════
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String   title;
  final String   subtitle;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.bgMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: AppColors.textHint),
            ),
            const SizedBox(height: 16),
            Text(title,
              style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
              )),
            const SizedBox(height: 6),
            Text(subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
          ],
        ),
      ),
    );
  }
}