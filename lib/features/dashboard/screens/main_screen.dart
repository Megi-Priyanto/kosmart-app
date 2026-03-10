import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../shared/models/auth_provider.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../billing/screens/billing_screen.dart';
import '../../status/screens/status_screen.dart';
import '../../profile/screens/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Mirror: Home | Pembayaran | Status | Profil
  static const List<Widget> _screens = [
    DashboardScreen(),
    BillingScreen(),
    StatusScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isTenant = context.watch<AuthProvider>().isTenant;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC), // bg-slate-50
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: _BottomNav(
          currentIndex: _currentIndex,
          isTenant: isTenant,
          onTap: (i) => setState(() => _currentIndex = i),
          onDisabledTap: _showDisabledSnackbar,
        ),
      ),
    );
  }

  void _showDisabledSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Pembayaran hanya tersedia setelah Anda memiliki kamar aktif.',
          style: TextStyle(fontFamily: 'Inter', fontSize: 13),
        ),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  _BottomNav — mirror dari bottom-nav.blade.php
// ═══════════════════════════════════════════════════════════════
class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.currentIndex,
    required this.isTenant,
    required this.onTap,
    required this.onDisabledTap,
  });

  final int currentIndex;
  final bool isTenant;
  final ValueChanged<int> onTap;
  final VoidCallback onDisabledTap;

  // Identik dengan ikon di blade:
  // fa-house, fa-money-bill-wave, fa-clipboard-list, fa-user
  static const _items = [
    _NavDef(index: 0, label: 'Home',
        icon: Icons.house_rounded,          // ≈ fa-house
        requiresTenant: false),
    _NavDef(index: 1, label: 'Pembayaran',
        icon: Icons.payments_rounded,       // ≈ fa-money-bill-wave
        requiresTenant: true),
    _NavDef(index: 2, label: 'Status',
        icon: Icons.assignment_outlined,    // ≈ fa-clipboard-list
        requiresTenant: false),
    _NavDef(index: 3, label: 'Profil',
        icon: Icons.person_rounded,        // ≈ fa-user
        requiresTenant: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      // Mirror: background #fff, border-top rgba(15,23,42,0.1),
      //         box-shadow 0 -4px 16px rgba(15,23,42,0.08)
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0x1A0F172A), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        // Mirror: py-2
        child: SizedBox(
          height: 58,
          child: Row(
            // Mirror: justify-around
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _items.map((item) {
              final disabled = item.requiresTenant && !isTenant;
              final active = currentIndex == item.index && !disabled;

              // Mirror warna:
              // aktif   → text-amber-600  #d97706
              // disable → text-slate-300  #cbd5e1 (cursor-not-allowed)
              // normal  → text-slate-400  #94a3b8
              final color = disabled
                  ? const Color(0xFFCBD5E1)
                  : active
                      ? const Color(0xFFD97706)
                      : const Color(0xFF94A3B8);

              return GestureDetector(
                onTap: disabled ? onDisabledTap : () => onTap(item.index),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Highlight pill — tidak ada di blade tapi UX mobile
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFFFEF3C7) // amber-100
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(item.icon, size: 21, color: color),
                      ),
                      const SizedBox(height: 1),
                      // Mirror: text-xs (≈10sp)
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: color,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ─── Data model ───────────────────────────────────────────────
class _NavDef {
  const _NavDef({
    required this.index,
    required this.label,
    required this.icon,
    required this.requiresTenant,
  });
  final int index;
  final String label;
  final IconData icon;
  final bool requiresTenant;
}

// ─── Extension agar clipboard icon tersedia ───────────────────
extension on Icons {
  // ignore: unused_element
  static const IconData clipboard_outlined =
      IconData(0xe14a, fontFamily: 'MaterialIcons');
}