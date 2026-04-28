// lib/screens/home_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/classification_result.dart';
import '../models/history_item.dart';
import '../services/classifier_service.dart';
import '../utils/app_colors.dart';
import '../widgets/common_widgets.dart';
import 'result_screen.dart';
import 'scan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _classifier = ClassifierService(initial: ModelType.efficientnetB0);
  final _picker     = ImagePicker();

  Map<String, int>        _stats    = {};
  List<ClassificationResult> _recent = [];
  bool _loadingModel = true;
  bool _processing   = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await Future.wait([_loadModel(), _loadData()]);
  }

  Future<void> _loadModel() async {
    try {
      await _classifier.loadModel();
    } catch (_) {}
    if (mounted) setState(() => _loadingModel = false);
  }

  Future<void> _loadData() async {
    final stats  = await HistoryService.getStats();
    final all    = await HistoryService.loadAll();
    if (mounted) setState(() {
      _stats  = stats;
      _recent = all.take(3).toList();
    });
  }

  Future<void> _pickAndClassify(ImageSource source) async {
    if (_loadingModel || _processing) return;
    final xfile = await _picker.pickImage(
      source:       source,
      imageQuality: 100,
      maxWidth:     1024,
      maxHeight:    1024,
    );
    if (xfile == null || !mounted) return;

    setState(() => _processing = true);
    try {
      final result = await _classifier.classify(xfile.path);
      await HistoryService.save(result);
      await _loadData();
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => ResultScreen(result: result),
      )).then((_) => _loadData());
    } catch (e) {
      _showSnack('Gagal memproses gambar: $e');
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.berat),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(child: _buildHeroBanner()),
            SliverToBoxAdapter(child: _buildQuickActions()),
            SliverToBoxAdapter(child: _buildStats()),
            SliverToBoxAdapter(child: _buildRecentSection()),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────
  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      backgroundColor: AppColors.bgPage,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.home_work_rounded, color: AppColors.primary, size: 20),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('WallScan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          Text('Deteksi Kerusakan Dinding',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.textSecondary)),
        ],
      ),
      actions: [
        if (_loadingModel)
          const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
          )
        else
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(width: 6, height: 6,
                    decoration: const BoxDecoration(color: AppColors.aman, shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  const Text('Siap', style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ── Hero Banner ───────────────────────────────────────────
  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      height: 160,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFF3B82F6)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          // Dekorasi lingkaran
          Positioned(right: -20, top: -30,
            child: Container(width: 130, height: 130,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.07), shape: BoxShape.circle))),
          Positioned(right: 40, bottom: -40,
            child: Container(width: 100, height: 100,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), shape: BoxShape.circle))),
          Positioned(left: -20, bottom: -20,
            child: Container(width: 80, height: 80,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), shape: BoxShape.circle))),

          // Konten
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_rounded, size: 12, color: Colors.white70),
                      SizedBox(width: 4),
                      Text('Berbasis Deep Learning CNN',
                        style: TextStyle(fontSize: 11, color: Colors.white70)),
                    ],
                  ),
                ),
                const Spacer(),
                const Text('Analisis Kerusakan\nDinding Secara Instan',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                    color: Colors.white, height: 1.2)),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    _ModelPill(label: 'ResNet-50'),
                    SizedBox(width: 6),
                    _ModelPill(label: 'EfficientNet-B0'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Quick Actions ─────────────────────────────────────────
  Widget _buildQuickActions() {
    final disabled = _loadingModel || _processing;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: _ActionCard(
              icon:     Icons.camera_alt_rounded,
              label:    'Foto Kamera',
              subtitle: 'Ambil foto langsung',
              color:    AppColors.primary,
              primary:  true,
              loading:  _processing,
              disabled: disabled,
              onTap:    () => _pickAndClassify(ImageSource.camera),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ActionCard(
              icon:     Icons.photo_library_rounded,
              label:    'Dari Galeri',
              subtitle: 'Pilih foto tersimpan',
              color:    AppColors.secondary,
              primary:  false,
              loading:  false,
              disabled: disabled,
              onTap:    () => _pickAndClassify(ImageSource.gallery),
            ),
          ),
        ],
      ),
    );
  }

  // ── Statistik ─────────────────────────────────────────────
  Widget _buildStats() {
    final total  = _stats['total']  ?? 0;
    final berat  = _stats['berat']  ?? 0;
    final aman   = _stats['aman']   ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Ringkasan Deteksi'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              StatChip(value: '$total', label: 'Total Scan'),
              const SizedBox(width: 8),
              StatChip(value: '$berat', label: 'Kritis',  valueColor: AppColors.berat),
              const SizedBox(width: 8),
              StatChip(value: '$aman',  label: 'Aman',    valueColor: AppColors.aman),
            ],
          ),
        ),
      ],
    );
  }

  // ── Deteksi Terakhir ──────────────────────────────────────
  Widget _buildRecentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Deteksi Terakhir'),
        if (_recent.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: EmptyState(
              icon:     Icons.history_rounded,
              title:    'Belum ada riwayat',
              subtitle: 'Mulai scan dinding untuk melihat hasil di sini',
            ),
          )
        else
          ...(_recent.map((r) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: _HistoryCard(
              result:  r,
              onTap:   () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ResultScreen(result: r))),
            ),
          ))),
      ],
    );
  }

  @override
  void dispose() {
    _classifier.dispose();
    super.dispose();
  }
}

// ── Sub-widget: Model Pill ─────────────────────────────────
class _ModelPill extends StatelessWidget {
  final String label;
  const _ModelPill({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.18),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(label, style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600)),
  );
}

// ── Sub-widget: Action Card ────────────────────────────────
class _ActionCard extends StatelessWidget {
  final IconData   icon;
  final String     label;
  final String     subtitle;
  final Color      color;
  final bool       primary;
  final bool       loading;
  final bool       disabled;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon, required this.label, required this.subtitle,
    required this.color, required this.primary, required this.loading,
    required this.disabled, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: disabled ? 0.5 : 1.0,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:        primary ? color : color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border:       primary ? null : Border.all(color: color.withOpacity(0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  color: primary ? Colors.white.withOpacity(0.2) : color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: loading
                    ? Center(child: SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2,
                          color: primary ? Colors.white : color)))
                    : Icon(icon, color: primary ? Colors.white : color, size: 20),
              ),
              const SizedBox(height: 12),
              Text(label,
                style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: primary ? Colors.white : color)),
              const SizedBox(height: 2),
              Text(subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: primary ? Colors.white70 : color.withOpacity(0.7))),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sub-widget: History Card (di beranda) ─────────────────
class _HistoryCard extends StatelessWidget {
  final ClassificationResult result;
  final VoidCallback onTap;

  const _HistoryCard({required this.result, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dc   = result.damageClass;
    final time = '${result.timestamp.hour.toString().padLeft(2,'0')}:'
                 '${result.timestamp.minute.toString().padLeft(2,'0')}';
    return WsCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // Thumbnail
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              color: dc.light,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: dc.border),
            ),
            child: result.imagePath != null && File(result.imagePath!).existsSync()
                ? ClipRRect(borderRadius: BorderRadius.circular(11),
                    child: Image.file(File(result.imagePath!), fit: BoxFit.cover))
                : Icon(dc.icon, color: dc.color, size: 24),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.locationNote ?? 'Deteksi #${result.id.substring(result.id.length - 4)}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 3),
                Text('${result.modelUsed} · ${result.confidencePercent} · $time',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SeverityBadge(severity: dc.severity, small: true),
        ],
      ),
    );
  }
}