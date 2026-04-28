// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/history_screen.dart';
import 'screens/about_screen.dart';
import 'utils/app_theme.dart';
import 'utils/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const WallScanApp());
}

class WallScanApp extends StatelessWidget {
  const WallScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WallScan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const MainShell(),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// MainShell — Bottom Navigation (4 menu utama)
// ══════════════════════════════════════════════════════════════
class MainShell extends StatefulWidget {
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  // Halaman-halaman utama
  static const List<Widget> _pages = [
    HomeScreen(),
    ScanScreen(),
    HistoryScreen(),
    AboutScreen(),
  ];

  // Konfigurasi item navigasi
  static const List<_NavItem> _navItems = [
    _NavItem(icon: Icons.home_rounded,         activeIcon: Icons.home_rounded,         label: 'Beranda'),
    _NavItem(icon: Icons.document_scanner_outlined, activeIcon: Icons.document_scanner_rounded, label: 'Scan'),
    _NavItem(icon: Icons.history_rounded,      activeIcon: Icons.history_rounded,      label: 'Riwayat'),
    _NavItem(icon: Icons.info_outline_rounded, activeIcon: Icons.info_rounded,         label: 'Tentang'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack: semua halaman tetap di memori (state tersimpan)
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(_navItems.length, (i) {
              final item   = _navItems[i];
              final active = i == _currentIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _currentIndex = i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: active ? AppColors.primaryLight : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          active ? item.activeIcon : item.icon,
                          size: 22,
                          color: active ? AppColors.primary : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                          color: active ? AppColors.primary : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String   label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}