import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/format_helper.dart';
import '../../../shared/widgets/app_widgets.dart';

/// Screen: Status Booking — meniru halaman status.blade.php
class BookingStatusScreen extends StatelessWidget {
  final Map<String, dynamic> rent;
  const BookingStatusScreen({super.key, required this.rent});

  @override
  Widget build(BuildContext context) {
    final status = rent['status'] as String? ?? 'pending';
    final room = rent['room'] as Map<String, dynamic>? ?? {};
    final createdAt = _parseDate(rent['created_at']);
    final startDate = _parseDate(rent['start_date']);
    final endDate = _parseDate(rent['end_date']);
    final updatedAt = _parseDate(rent['updated_at']);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Status Booking',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('History', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE2E8F0)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── STATUS TIMELINE CARD ──────────────────────────────
          _buildTimelineCard(status, createdAt, updatedAt, startDate),
          const SizedBox(height: 16),

          // ── INFO KAMAR + PEMBAYARAN (stacked vertikal) ───────
          _buildInfoKamarCard(room),
          const SizedBox(height: 12),
          _buildInfoPembayaranCard(rent, status),
          const SizedBox(height: 16),

          // ── JADWAL CARD ───────────────────────────────────────
          _buildJadwalCard(createdAt, startDate, endDate, status),
          const SizedBox(height: 16),

          // ── STATUS MESSAGE ────────────────────────────────────
          _buildStatusMessage(status, startDate, rent),
          const SizedBox(height: 16),

          // ── HUBUNGI ADMIN ─────────────────────────────────────
          _buildContactCard(room),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────
  // TIMELINE CARD (titik-titik progress seperti web)
  // ──────────────────────────────────────────────────────────
  Widget _buildTimelineCard(String status, DateTime? createdAt, DateTime? updatedAt, DateTime? startDate) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Status Saat Ini',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 12),

        // Status badge
        _buildStatusBadge(status),
        const SizedBox(height: 20),

        // Timeline
        Stack(children: [
          // Garis vertikal
          Positioned(
            left: 15, top: 0, bottom: 0,
            child: Container(width: 2, color: _statusLineColor(status)),
          ),
          Column(children: [
            _timelineStep(
              icon: Icons.check_rounded,
              color: const Color(0xFF16A34A),
              isDone: true,
              title: 'Booking Diterima',
              subtitle: createdAt != null ? DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(createdAt) + ' WIB' : '-',
              desc: 'Booking Anda telah kami terima dan sedang diproses',
            ),
            const SizedBox(height: 20),
            _timelineStep(
              icon: _step2Icon(status),
              color: _step2Color(status),
              isDone: status != 'pending',
              isActive: status == 'pending',
              isPulse: status == 'pending',
              title: _step2Title(status),
              subtitle: status == 'pending'
                  ? 'Estimasi: 1×24 jam'
                  : updatedAt != null ? DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(updatedAt) + ' WIB' : '-',
              desc: _step2Desc(status),
            ),
            const SizedBox(height: 20),
            _timelineStep(
              icon: status == 'active' ? Icons.check_rounded : Icons.attach_money_rounded,
              color: status == 'active' ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1),
              isDone: status == 'active',
              title: 'Pembayaran Lunas',
              subtitle: status == 'active' ? 'Selesai' : 'Menunggu persetujuan',
              desc: 'Pembayaran sisa dan mulai menempati kamar',
            ),
            const SizedBox(height: 20),
            _timelineStep(
              icon: Icons.home_outlined,
              color: (status == 'active' && startDate != null && startDate.isBefore(DateTime.now()))
                  ? const Color(0xFF16A34A)
                  : const Color(0xFFCBD5E1),
              isDone: status == 'active' && startDate != null && startDate.isBefore(DateTime.now()),
              title: 'Mulai Menempati',
              subtitle: startDate != null ? DateFormat('dd MMM yyyy', 'id_ID').format(startDate) : '-',
              desc: 'Anda dapat mulai menempati kamar pada tanggal ini',
              isLast: true,
            ),
          ]),
        ]),
      ]),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg; Color text; Color ring; IconData icon; String label;
    switch (status) {
      case 'active':
        bg = const Color(0xFFDCFCE7); text = const Color(0xFF166534);
        ring = const Color(0xFF86EFAC); icon = Icons.check_circle_outline_rounded;
        label = 'Booking Aktif'; break;
      case 'cancelled':
        bg = const Color(0xFFFEE2E2); text = const Color(0xFF991B1B);
        ring = const Color(0xFFFCA5A5); icon = Icons.cancel_outlined;
        label = 'Dibatalkan'; break;
      default:
        bg = const Color(0xFFFEF9C3); text = const Color(0xFF854D0E);
        ring = const Color(0xFFFDE047); icon = Icons.access_time_rounded;
        label = 'Menunggu Konfirmasi';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ring),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 18, color: text),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: text, fontFamily: 'Inter')),
      ]),
    );
  }

  Widget _timelineStep({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String desc,
    bool isDone = false,
    bool isActive = false,
    bool isPulse = false,
    bool isLast = false,
  }) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(16),
          border: isActive ? Border.all(color: color.withOpacity(0.4), width: 4) : null,
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 2),
        Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontFamily: 'Inter')),
        const SizedBox(height: 2),
        Text(desc, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
      ])),
    ]);
  }

  // ──────────────────────────────────────────────────────────
  // INFO KAMAR
  // ──────────────────────────────────────────────────────────
  Widget _buildInfoKamarCard(Map room) {
    final images = room['images'];
    final fotoUrl = (images is List && images.isNotEmpty)
        ? FormatHelper.imageUrl(images.first as String?)
        : FormatHelper.imageUrl(room['foto'] as String?);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Informasi Kamar',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Foto kamar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: fotoUrl != null && fotoUrl.isNotEmpty
                ? Image.network(fotoUrl, height: 90, width: 90, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _kamarPlaceholder(size: 90))
                : _kamarPlaceholder(size: 90),
          ),
          const SizedBox(width: 14),
          // Info items
          Expanded(child: Column(children: [
            _infoItem('No. Kamar', room['room_number']?.toString() ?? '-'),
            _infoItem('Lantai', room['floor']?.toString() ?? '-'),
            _infoItem('Tipe', room['type']?.toString() ?? '-'),
            _infoItem('Ukuran', '${room['size'] ?? '-'} m²'),
          ])),
        ]),
      ]),
    );
  }

  Widget _kamarPlaceholder({double size = 100}) => Container(
    height: size, width: size,
    decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
    child: const Icon(Icons.meeting_room_rounded, size: 36, color: Color(0xFFCBD5E1)),
  );

  Widget _infoItem(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
      Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B), fontFamily: 'Inter')),
    ]),
  );

  // ──────────────────────────────────────────────────────────
  // INFO PEMBAYARAN
  // ──────────────────────────────────────────────────────────
  Widget _buildInfoPembayaranCard(Map rent, String status) {
    final monthlyRent = double.tryParse(rent['monthly_rent']?.toString() ?? '0') ?? 0;
    final depositPaid = double.tryParse(rent['deposit_paid']?.toString() ?? '0') ?? 0;
    final sisa = monthlyRent - depositPaid;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Informasi Pembayaran',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 12),
        _infoItem('Harga/Bulan', FormatHelper.formatCurrency(monthlyRent)),
        _infoItem('DP Dibayar', FormatHelper.formatCurrency(depositPaid)),
        const Divider(color: Color(0xFFE2E8F0), height: 16),
        // Sisa (orange, mirip web)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(8)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Sisa Bayar', style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontFamily: 'Inter')),
            Text(FormatHelper.formatCurrency(sisa),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFFF59E0B), fontFamily: 'Inter')),
          ]),
        ),
        const SizedBox(height: 12),
        // Status payment note
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: status == 'active' ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: status == 'active' ? const Color(0xFF86EFAC) : const Color(0xFFFDE047)),
          ),
          child: Text(
            status == 'active'
                ? '✓ Pembayaran telah diverifikasi'
                : 'Sisa pembayaran akan diinformasikan setelah booking disetujui',
            style: TextStyle(fontSize: 11, fontFamily: 'Inter',
              color: status == 'active' ? const Color(0xFF16A34A) : const Color(0xFFB45309)),
          ),
        ),
      ]),
    );
  }

  // ──────────────────────────────────────────────────────────
  // JADWAL CARD
  // ──────────────────────────────────────────────────────────
  Widget _buildJadwalCard(DateTime? createdAt, DateTime? startDate, DateTime? endDate, String status) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFBEB), Color(0xFFFFF7ED)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Jadwal',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _jadwalItem('Tanggal Booking',
            createdAt != null ? DateFormat('dd MMM yyyy', 'id_ID').format(createdAt) : '-',
            createdAt != null ? _timeAgo(createdAt) : '')),
          Expanded(child: _jadwalItem('Mulai Sewa',
            startDate != null ? DateFormat('dd MMM yyyy', 'id_ID').format(startDate) : '-',
            startDate != null ? (startDate.isAfter(DateTime.now()) ? _timeAgo(startDate) : 'Sudah dimulai') : '')),
          Expanded(child: _jadwalItem('Status Sewa',
            endDate != null ? 'Berakhir ${DateFormat('dd MMM yyyy', 'id_ID').format(endDate)}' : 'Aktif',
            endDate != null ? _timeAgo(endDate) : 'Tidak ada batas waktu')),
        ]),
      ]),
    );
  }

  Widget _jadwalItem(String label, String value, String sub) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
      const SizedBox(height: 3),
      Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
      if (sub.isNotEmpty) Text(sub, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
    ],
  );

  // ──────────────────────────────────────────────────────────
  // STATUS MESSAGE (banner kiri)
  // ──────────────────────────────────────────────────────────
  Widget _buildStatusMessage(String status, DateTime? startDate, Map rent) {
    if (status == 'pending') {
      return _bannerCard(
        color: const Color(0xFFFEF9C3), borderColor: const Color(0xFFFDE047),
        iconColor: const Color(0xFFB45309), icon: Icons.access_time_rounded,
        title: 'Menunggu Konfirmasi Admin',
        body: 'Booking Anda sedang ditinjau oleh admin. Tim kami akan menghubungi Anda dalam 1×24 jam.\n\nPastikan nomor telepon Anda aktif: ${rent['user']?['phone'] ?? 'Belum diisi'}',
      );
    } else if (status == 'active') {
      return _bannerCard(
        color: const Color(0xFFF0FDF4), borderColor: const Color(0xFF86EFAC),
        iconColor: const Color(0xFF16A34A), icon: Icons.check_circle_outline_rounded,
        title: 'Booking Aktif',
        body: 'Selamat! Booking Anda telah disetujui. Anda dapat mulai menempati kamar pada tanggal ${startDate != null ? DateFormat('dd MMMM yyyy', 'id_ID').format(startDate) : '-'}.\n\nSilakan hubungi admin untuk pengambilan kunci.',
      );
    } else if (status == 'cancelled') {
      return _bannerCard(
        color: const Color(0xFFFEF2F2), borderColor: const Color(0xFFFCA5A5),
        iconColor: const Color(0xFFDC2626), icon: Icons.cancel_outlined,
        title: 'Booking Dibatalkan',
        body: 'Mohon maaf, booking Anda telah dibatalkan. Silakan hubungi admin untuk informasi lebih lanjut.',
      );
    }
    return const SizedBox();
  }

  Widget _bannerCard({
    required Color color, required Color borderColor, required Color iconColor,
    required IconData icon, required String title, required String body,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color, borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: borderColor, width: 4)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: iconColor, fontFamily: 'Inter')),
          const SizedBox(height: 4),
          Text(body, style: TextStyle(fontSize: 12, color: iconColor.withOpacity(0.8), fontFamily: 'Inter', height: 1.5)),
        ])),
      ]),
    );
  }

  // ──────────────────────────────────────────────────────────
  // CONTACT ADMIN
  // ──────────────────────────────────────────────────────────
  Widget _buildContactCard(Map room) {
    final kosInfo = room['kos_info'] ?? room['kosInfo'] ?? {};
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Hubungi Admin',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _contactButton(
            icon: Icons.phone_outlined, label: 'Telepon',
            value: kosInfo['phone']?.toString() ?? '081234567890',
            color: const Color(0xFF2563EB), bg: const Color(0xFFEFF6FF),
          )),
          const SizedBox(width: 10),
          Expanded(child: _contactButton(
            icon: Icons.chat_outlined, label: 'WhatsApp',
            value: kosInfo['whatsapp']?.toString() ?? '081234567890',
            color: const Color(0xFF16A34A), bg: const Color(0xFFF0FDF4),
          )),
          if (kosInfo['email'] != null) ...[
            const SizedBox(width: 10),
            Expanded(child: _contactButton(
              icon: Icons.email_outlined, label: 'Email',
              value: kosInfo['email']?.toString() ?? '',
              color: const Color(0xFF7C3AED), bg: const Color(0xFFF5F3FF),
            )),
          ],
        ]),
      ]),
    );
  }

  Widget _contactButton({required IconData icon, required String label, required String value, required Color color, required Color bg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color, fontFamily: 'Inter'),
          textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    );
  }

  // ──────────────────────────────────────────────────────────
  // HELPERS
  // ──────────────────────────────────────────────────────────
  DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }

  Color _statusLineColor(String status) {
    switch (status) {
      case 'active': return const Color(0xFF86EFAC);
      case 'cancelled': return const Color(0xFFFCA5A5);
      default: return const Color(0xFFFDE047);
    }
  }

  IconData _step2Icon(String status) {
    switch (status) {
      case 'active': return Icons.check_rounded;
      case 'cancelled': return Icons.close_rounded;
      default: return Icons.access_time_rounded;
    }
  }

  Color _step2Color(String status) {
    switch (status) {
      case 'active': return const Color(0xFF16A34A);
      case 'cancelled': return const Color(0xFFDC2626);
      default: return const Color(0xFFEAB308);
    }
  }

  String _step2Title(String status) {
    switch (status) {
      case 'active': return 'Disetujui Admin';
      case 'cancelled': return 'Dibatalkan';
      default: return 'Sedang Ditinjau Admin';
    }
  }

  String _step2Desc(String status) {
    switch (status) {
      case 'active': return 'Pembayaran telah diverifikasi dan booking Anda disetujui';
      case 'cancelled': return 'Booking dibatalkan oleh admin';
      default: return 'Admin sedang memverifikasi pembayaran dan ketersediaan kamar';
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = dt.difference(DateTime.now());
    if (diff.inDays.abs() == 0) return 'Hari ini';
    if (diff.inDays > 0) return '${diff.inDays} hari lagi';
    return '${diff.inDays.abs()} hari lalu';
  }
}