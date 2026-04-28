// lib/screens/scan_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/classification_result.dart';
import '../models/history_item.dart';
import '../services/classifier_service.dart';
import '../utils/app_colors.dart';
import '../widgets/common_widgets.dart';
import 'result_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  @override
  bool get wantKeepAlive => true;

  final _picker = ImagePicker();
  final _classifier = ClassifierService(initial: ModelType.efficientnetB0);

  ModelType  _selectedModel = ModelType.efficientnetB0;
  String?    _previewPath;
  bool       _loadingModel  = true;
  bool       _processing    = false;
  String     _statusText    = 'Memuat model...';

  late AnimationController _scanAnim;
  late Animation<double>   _scanLine;

  @override
  void initState() {
    super.initState();
    _setupAnimation();
    _loadModel(_selectedModel);
  }

  void _setupAnimation() {
    _scanAnim = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _scanLine = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scanAnim, curve: Curves.easeInOut));
  }

  Future<void> _loadModel(ModelType type) async {
    setState(() { _loadingModel = true; _statusText = 'Memuat ${type.displayName}...'; });
    try {
      await _classifier.loadModel(type: type);
      setState(() { _loadingModel = false; _statusText = 'Model siap digunakan'; });
    } catch (e) {
      setState(() { _loadingModel = false; _statusText = 'Gagal memuat model'; });
    }
  }

  Future<void> _switchModel(ModelType type) async {
    if (type == _selectedModel) return;
    setState(() => _selectedModel = type);
    await _loadModel(type);
  }

  Future<void> _pickImage(ImageSource source) async {
    final xfile = await _picker.pickImage(
      source: source, imageQuality: 100, maxWidth: 1024, maxHeight: 1024,
    );
    if (xfile == null) return;
    setState(() => _previewPath = xfile.path);
  }

  Future<void> _runDetection() async {
    if (_previewPath == null || _processing || _loadingModel) return;
    setState(() => _processing = true);
    try {
      final result = await _classifier.classify(_previewPath!);
      await HistoryService.save(result);
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => ResultScreen(result: result),
      ));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.berat));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    _buildViewfinder(),
                    const SizedBox(height: 14),
                    _buildModelSelector(),
                    const SizedBox(height: 14),
                    _buildTipsCard(),
                    const SizedBox(height: 16),
                    _buildSourceButtons(),
                    const SizedBox(height: 12),
                    _buildDetectButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Scan Dinding',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                Text('Foto atau pilih gambar dari galeri',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          ),
          // Status model
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _loadingModel ? AppColors.bgMuted : AppColors.amanLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _loadingModel ? AppColors.border : AppColors.amanBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_loadingModel)
                  const SizedBox(width: 10, height: 10,
                    child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.textSecondary))
                else
                  Container(width: 6, height: 6,
                    decoration: const BoxDecoration(color: AppColors.aman, shape: BoxShape.circle)),
                const SizedBox(width: 5),
                Text(_loadingModel ? 'Memuat...' : 'Siap',
                  style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600,
                    color: _loadingModel ? AppColors.textSecondary : AppColors.aman,
                  )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Viewfinder / Preview ──────────────────────────────────
  Widget _buildViewfinder() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color:        AppColors.bgMuted,
        borderRadius: BorderRadius.circular(20),
        border:       Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Preview gambar jika sudah dipilih
          if (_previewPath != null)
            Image.file(File(_previewPath!), fit: BoxFit.cover)
          else
            _buildEmptyViewfinder(),

          // Overlay scan line (animasi)
          if (_previewPath == null)
            AnimatedBuilder(
              animation: _scanLine,
              builder: (_, __) => Positioned(
                left: 0, right: 0,
                top: _scanLine.value * 200,
                child: Container(
                  height: 1.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      AppColors.primary.withOpacity(0),
                      AppColors.primary.withOpacity(0.7),
                      AppColors.primary.withOpacity(0),
                    ]),
                  ),
                ),
              ),
            ),

          // Sudut scanner
          ..._buildCorners(),

          // Tombol hapus preview
          if (_previewPath != null)
            Positioned(
              top: 10, right: 10,
              child: GestureDetector(
                onTap: () => setState(() => _previewPath = null),
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyViewfinder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.camera_alt_rounded, color: AppColors.primary, size: 26),
        ),
        const SizedBox(height: 10),
        const Text('Belum ada gambar dipilih',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        const Text('Gunakan tombol di bawah untuk memilih foto',
          style: TextStyle(fontSize: 11, color: AppColors.textHint)),
      ],
    );
  }

  List<Widget> _buildCorners() {
    const size   = 22.0;
    const thick  = 2.5;
    const radius = 5.0;
    const color  = AppColors.primary;
    const pad    = 12.0;
    Widget corner({required AlignmentGeometry align, required BorderRadius br}) =>
      Positioned.fill(
        child: Align(alignment: align,
          child: Padding(
            padding: const EdgeInsets.all(pad),
            child: SizedBox(width: size, height: size,
              child: DecoratedBox(decoration: BoxDecoration(
                border: Border(
                  top:    br.topLeft    != Radius.zero ? const BorderSide(color: color, width: thick) : BorderSide.none,
                  left:   br.topLeft    != Radius.zero ? const BorderSide(color: color, width: thick) : BorderSide.none,
                  bottom: br.bottomLeft != Radius.zero ? const BorderSide(color: color, width: thick) : BorderSide.none,
                  right:  br.topRight   != Radius.zero ? const BorderSide(color: color, width: thick) : BorderSide.none,
                ),
                borderRadius: br,
              ))),
          ),
        ),
      );
    return [
      corner(align: Alignment.topLeft,     br: const BorderRadius.only(topLeft:     Radius.circular(radius))),
      corner(align: Alignment.topRight,    br: const BorderRadius.only(topRight:    Radius.circular(radius))),
      corner(align: Alignment.bottomLeft,  br: const BorderRadius.only(bottomLeft:  Radius.circular(radius))),
      corner(align: Alignment.bottomRight, br: const BorderRadius.only(bottomRight: Radius.circular(radius))),
    ];
  }

  // ── Pilih Model ───────────────────────────────────────────
  Widget _buildModelSelector() {
    return WsCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Model CNN',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 10),
          ModelToggle(selected: _selectedModel, onChanged: _switchModel),
          const SizedBox(height: 10),
          // Info model terpilih
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _selectedModel == ModelType.efficientnetB0
                        ? 'EfficientNet-B0: Lebih ringan, inferensi cepat, akurasi tinggi (direkomendasikan)'
                        : 'ResNet-50: Arsitektur dalam, akurasi tinggi, inferensi lebih lama',
                    style: const TextStyle(fontSize: 11, color: AppColors.primary, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Tips Foto ─────────────────────────────────────────────
  Widget _buildTipsCard() {
    const tips = [
      (Icons.straighten_rounded,          'Jarak 30–60 cm dari permukaan dinding'),
      (Icons.wb_sunny_rounded,            'Pencahayaan cukup, hindari bayangan kuat'),
      (Icons.crop_rotate_rounded,         'Posisikan kamera tegak lurus ke dinding'),
      (Icons.zoom_in_rounded,             'Pastikan area kerusakan terlihat jelas'),
    ];
    return WsCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tips_and_updates_rounded, size: 15, color: AppColors.primary),
              SizedBox(width: 6),
              Text('Tips Foto Terbaik',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 10),
          ...tips.map((t) => Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(t.$1, size: 14, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(t.$2,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
              ],
            ),
          )),
        ],
      ),
    );
  }

  // ── Tombol Sumber Gambar ──────────────────────────────────
  Widget _buildSourceButtons() {
    return Row(
      children: [
        Expanded(
          child: _SourceButton(
            icon:    Icons.camera_alt_rounded,
            label:   'Kamera',
            color:   AppColors.primary,
            onTap:   () => _pickImage(ImageSource.camera),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SourceButton(
            icon:    Icons.photo_library_rounded,
            label:   'Galeri',
            color:   AppColors.secondary,
            onTap:   () => _pickImage(ImageSource.gallery),
          ),
        ),
      ],
    );
  }

  // ── Tombol Deteksi ────────────────────────────────────────
  Widget _buildDetectButton() {
    final canDetect = _previewPath != null && !_processing && !_loadingModel;
    return FilledButton.icon(
      onPressed: canDetect ? _runDetection : null,
      icon: _processing
          ? const SizedBox(width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : const Icon(Icons.search_rounded, size: 20),
      label: Text(_processing ? 'Menganalisis...' : 'Mulai Deteksi'),
      style: FilledButton.styleFrom(
        backgroundColor: canDetect ? AppColors.primary : AppColors.bgMuted,
        foregroundColor: canDetect ? Colors.white : AppColors.textHint,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  void dispose() {
    _scanAnim.dispose();
    _classifier.dispose();
    super.dispose();
  }
}

class _SourceButton extends StatelessWidget {
  final IconData    icon;
  final String      label;
  final Color       color;
  final VoidCallback onTap;

  const _SourceButton({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    ),
  );
}