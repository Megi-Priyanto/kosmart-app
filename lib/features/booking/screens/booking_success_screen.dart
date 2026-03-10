import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Screen: Booking Berhasil — meniru success.blade.php
class BookingSuccessScreen extends StatelessWidget {
  final String? userEmail;
  const BookingSuccessScreen({super.key, this.userEmail});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: const Text('Booking Berhasil',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE2E8F0)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const SizedBox(height: 24),

          // ── SUCCESS ICON (mirip web) ────────────────────────
          Container(
            width: 96, height: 96,
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(48),
            ),
            child: const Icon(Icons.check_circle_rounded, size: 52, color: Color(0xFF16A34A)),
          ),
          const SizedBox(height: 20),
          const Text('Booking Berhasil!',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF1E293B), fontFamily: 'Inter')),
          const SizedBox(height: 6),
          const Text('Terima kasih telah melakukan booking di KosSmart',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Color(0xFF64748B), fontFamily: 'Inter')),
          const SizedBox(height: 32),

          // ── INFO CARD (3 item amber border, mirip web) ──────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(children: [
              _infoItem(
                iconColor: const Color(0xFF16A34A),
                icon: Icons.check_circle_outline_rounded,
                title: 'Booking dalam proses verifikasi',
                desc: 'Tim kami akan menghubungi Anda dalam 1×24 jam untuk konfirmasi',
              ),
              const SizedBox(height: 12),
              _infoItem(
                iconColor: const Color(0xFF7C3AED),
                icon: Icons.email_outlined,
                title: 'Cek email Anda',
                desc: userEmail != null
                    ? 'Kami telah mengirimkan konfirmasi booking ke $userEmail'
                    : 'Kami telah mengirimkan konfirmasi booking ke email Anda',
              ),
              const SizedBox(height: 12),
              _infoItem(
                iconColor: const Color(0xFF7C3AED),
                icon: Icons.assignment_outlined,
                title: 'Status booking',
                desc: 'Anda dapat melihat status booking Anda di dashboard',
              ),
            ]),
          ),
          const SizedBox(height: 24),

          // ── LANGKAH SELANJUTNYA (ungu, mirip web) ───────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF5F3FF), Color(0xFFEEF2FF)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDDD6FE)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Langkah Selanjutnya',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
              const SizedBox(height: 16),
              _nextStep(1, 'Tunggu konfirmasi dari admin melalui telepon atau WhatsApp'),
              const SizedBox(height: 12),
              _nextStep(2, 'Lakukan pembayaran sisa jika booking disetujui'),
              const SizedBox(height: 12),
              _nextStep(3, 'Serahkan dokumen identitas (KTP/SIM/Paspor)'),
              const SizedBox(height: 12),
              _nextStep(4, 'Terima kunci kamar dan mulai menempati'),
            ]),
          ),
          const SizedBox(height: 24),

          // ── ACTION BUTTONS ──────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/main', (_) => false),
              icon: const Icon(Icons.home_outlined, size: 18),
              label: const Text('Ke Dashboard',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED), foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/rooms'),
              icon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF475569)),
              label: const Text('Lihat Kamar Lain',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF475569), fontFamily: 'Inter')),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                side: const BorderSide(color: Color(0xFFE2E8F0), width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ),
          const SizedBox(height: 24),

          // ── WHATSAPP LINK ─────────────────────────────────
          Column(children: [
            const Text('Ada pertanyaan?',
              style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.chat_outlined, size: 18, color: Color(0xFF16A34A)),
              label: const Text('Hubungi Kami via WhatsApp',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                  color: Color(0xFF16A34A), fontFamily: 'Inter')),
            ),
          ]),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _infoItem({required Color iconColor, required IconData icon, required String title, required String desc}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: const Color(0xFFF59E0B), width: 4)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
          const SizedBox(height: 3),
          Text(desc, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontFamily: 'Inter', height: 1.4)),
        ])),
      ]),
    );
  }

  Widget _nextStep(int num, String text) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 24, height: 24,
        decoration: BoxDecoration(color: const Color(0xFF7C3AED), borderRadius: BorderRadius.circular(12)),
        child: Center(child: Text('$num',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Inter'))),
      ),
      const SizedBox(width: 12),
      Expanded(child: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Text(text, style: const TextStyle(fontSize: 13, color: Color(0xFF475569), fontFamily: 'Inter', height: 1.4)),
      )),
    ]);
  }
}