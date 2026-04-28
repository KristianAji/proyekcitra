// lib/screens/result_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../models/classification_result.dart';
import '../utils/app_colors.dart';
import '../widgets/common_widgets.dart';

class ResultScreen extends StatefulWidget {
  final ClassificationResult result;

  const ResultScreen({super.key, required this.result});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  ClassificationResult get r => widget.result;
  DamageClass         get dc => r.damageClass;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        title: const Text('Hasil Deteksi'),
        backgroundColor: AppColors.bgPage,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => _showShareSheet(),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildImageCard(),
                const SizedBox(height: 14),
                _buildMainResult(),
                const SizedBox(height: 14),
                _buildAllClasses(),
                const SizedBox(height: 14),
                _buildRecommendation(),
                const SizedBox(height: 14),
                _buildInferenceInfo(),
                const SizedBox(height: 20),
                _buildActions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Gambar hasil ─────────────────────────────────────────
  Widget _buildImageCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: r.imagePath != null && File(r.imagePath!).existsSync()
                ? Image.file(File(r.imagePath!), fit: BoxFit.cover)
                : Container(
                    color: AppColors.bgMuted,
                    child: const Center(
                      child: Icon(Icons.image_not_supported_rounded,
                        size: 48, color: AppColors.textHint))),
          ),
          // Badge severity di atas gambar
          Positioned(
            top: 12, left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: dc.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(dc.icon, color: Colors.white, size: 12),
                  const SizedBox(width: 5),
                  Text(dc.severityLabel,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
            ),
          ),
          // Confidence di pojok kanan atas
          Positioned(
            top: 12, right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(r.confidencePercent,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Hasil utama ───────────────────────────────────────────
  Widget _buildMainResult() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: dc.light,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: dc.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: dc.color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(dc.icon, color: dc.color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dc.label,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    const SizedBox(height: 3),
                    SeverityBadge(severity: dc.severity, overrideLabel: dc.severityLabel),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(dc.description,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
          const SizedBox(height: 14),

          // Bar confidence utama
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Keyakinan Model',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              Text(r.confidencePercent,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: dc.color)),
            ],
          ),
          const SizedBox(height: 6),
          LinearPercentIndicator(
            lineHeight:        12,
            percent:           r.confidence.clamp(0.0, 1.0),
            progressColor:     dc.color,
            backgroundColor:   dc.color.withOpacity(0.15),
            barRadius:         const Radius.circular(6),
            padding:           EdgeInsets.zero,
            animation:         true,
            animationDuration: 800,
          ),

          // Peringatan keyakinan rendah
          if (!r.isReliable) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.ringanLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.ringanBorder),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.ringan),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Keyakinan di bawah 70%. Coba foto ulang dengan pencahayaan lebih baik.',
                      style: TextStyle(fontSize: 11, color: AppColors.ringan, height: 1.4)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Semua kelas ──────────────────────────────────────────
  Widget _buildAllClasses() {
    return WsCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Distribusi Skor Semua Kelas',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('Probabilitas per kategori kerusakan',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          ...List.generate(kDamageClasses.length, (i) {
            final cls   = kDamageClasses[i];
            final score = i < r.allScores.length ? r.allScores[i] : 0.0;
            return ConfidenceBar(
              damageClass:  cls,
              score:        score,
              highlighted:  cls.index == dc.index,
            );
          }),
        ],
      ),
    );
  }

  // ── Rekomendasi ─────────────────────────────────────────
  Widget _buildRecommendation() {
    return WsCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.lightbulb_rounded, size: 16, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              const Text('Rekomendasi Tindakan',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          Text(dc.recommendation,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.6)),
        ],
      ),
    );
  }

  // ── Info Inferensi ────────────────────────────────────────
  Widget _buildInferenceInfo() {
    final t = r.timestamp;
    final timeStr = '${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}';
    return WsCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          _InfoCell(label: 'Model',   value: r.modelUsed,           icon: Icons.memory_rounded),
          _vDivider(),
          _InfoCell(label: 'Waktu',   value: '${r.inferenceTimeMs} ms', icon: Icons.bolt_rounded),
          _vDivider(),
          _InfoCell(label: 'Pukul',   value: timeStr,                icon: Icons.schedule_rounded),
        ],
      ),
    );
  }

  Widget _vDivider() => Container(
    height: 36, width: 1, margin: const EdgeInsets.symmetric(horizontal: 8),
    color: AppColors.border,
  );

  // ── Tombol aksi ──────────────────────────────────────────
  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text('Scan Lagi'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            onPressed: _showShareSheet,
            icon: const Icon(Icons.share_rounded, size: 18),
            label: const Text('Bagikan'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }

  void _showShareSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 36, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text('Bagikan Hasil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Text(
              'Hasil: ${dc.label}\n'
              'Keyakinan: ${r.confidencePercent}\n'
              'Model: ${r.modelUsed}\n'
              'Waktu inferensi: ${r.inferenceTimeMs}ms',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.6)),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
}

class _InfoCell extends StatelessWidget {
  final String   label;
  final String   value;
  final IconData icon;
  const _InfoCell({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          textAlign: TextAlign.center),
      ],
    ),
  );
}