import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/format_helper.dart';

/// Screen: Status Pembatalan — meniru cancel-status.blade.php
class BookingCancelStatusScreen extends StatelessWidget {
  final Map<String, dynamic> cancelBooking;
  const BookingCancelStatusScreen({super.key, required this.cancelBooking});

  @override
  Widget build(BuildContext context) {
    final status = cancelBooking['status'] as String? ?? 'pending';
    final rent = cancelBooking['rent'] as Map<String, dynamic>? ?? {};
    final room = rent['room'] as Map<String, dynamic>? ?? {};
    final depositPaid = double.tryParse(rent['deposit_paid']?.toString() ?? '0') ?? 0;
    final createdAt = _parseDate(cancelBooking['created_at']);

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
        title: const Text('Status Pembatalan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/main', (_) => false),
            child: const Text('Dashboard', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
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

          // ── STATUS CARD ───────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Status header
              const Text('Status Saat Ini',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
              const SizedBox(height: 12),
              _buildStatusBadge(status),
              const SizedBox(height: 20),
              const Divider(color: Color(0xFFE2E8F0), height: 1),
              const SizedBox(height: 20),

              // Detail 2-column (mirip grid web)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Info Booking
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Informasi Booking',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
                  const SizedBox(height: 2),
                  const Divider(color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 8),
                  _detailItem('Kamar', room['room_number']?.toString() ?? '-'),
                  const SizedBox(height: 8),
                  _detailItem('DP Dibayar', FormatHelper.formatCurrency(depositPaid), valueColor: const Color(0xFFF59E0B), valueLarge: true),
                  const SizedBox(height: 8),
                  _detailItem('Tanggal Pengajuan',
                    createdAt != null ? DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(createdAt) : '-'),
                ])),
                const SizedBox(width: 16),
                // Rekening Pengembalian
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Rek. Pengembalian',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
                  const SizedBox(height: 2),
                  const Divider(color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 8),
                  _detailItem('Bank', cancelBooking['bank_name']?.toString() ?? '-'),
                  const SizedBox(height: 8),
                  _detailItem('No. Rekening', cancelBooking['account_number']?.toString() ?? '-'),
                  const SizedBox(height: 8),
                  _detailItem('Atas Nama', cancelBooking['account_holder_name']?.toString() ?? '-'),
                ])),
              ]),
            ]),
          ),
          const SizedBox(height: 16),

          // ── STATUS SPECIFIC CONTENT ───────────────────────────
          if (status == 'approved') _buildApprovedCard(cancelBooking),
          if (status == 'pending') _buildPendingCard(),
          if (status == 'rejected') _buildRejectedCard(cancelBooking),
        ]),
      ),
    );
  }

  // ── STATUS BADGE ───────────────────────────────────────────
  Widget _buildStatusBadge(String status) {
    Color bg; Color text; Color ring; IconData icon; String label;
    switch (status) {
      case 'approved':
        bg = const Color(0xFFDCFCE7); text = const Color(0xFF166534);
        ring = const Color(0xFF86EFAC); icon = Icons.check_circle_outline_rounded;
        label = 'Dana Dikembalikan'; break;
      case 'rejected':
        bg = const Color(0xFFFEE2E2); text = const Color(0xFF991B1B);
        ring = const Color(0xFFFCA5A5); icon = Icons.cancel_outlined;
        label = 'Ditolak'; break;
      default:
        bg = const Color(0xFFFEF9C3); text = const Color(0xFF854D0E);
        ring = const Color(0xFFFDE047); icon = Icons.access_time_rounded;
        label = 'Menunggu Proses Admin';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: ring)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 18, color: text),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: text, fontFamily: 'Inter')),
      ]),
    );
  }

  // ── APPROVED CARD ──────────────────────────────────────────
  Widget _buildApprovedCard(Map cancel) {
    final processedAt = _parseDate(cancel['processed_at']);
    final refundAmount = double.tryParse(cancel['refund_amount']?.toString() ?? '0') ?? 0;
    final refundProof = cancel['refund_proof'] as String?;
    final adminNotes = cancel['admin_notes'] as String?;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(16),
        border: Border(left: const BorderSide(color: Color(0xFF16A34A), width: 4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.check_circle_outline_rounded, color: Color(0xFF16A34A), size: 20),
          SizedBox(width: 8),
          Text('Dana Berhasil Dikembalikan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF166534), fontFamily: 'Inter')),
        ]),
        const SizedBox(height: 16),

        // Grid 2-col
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _approvedItem('Metode',
              '${cancel['refund_method'] == 'manual_transfer' ? 'Transfer Bank' : 'E-Wallet'} - ${(cancel['refund_sub_method'] ?? '').toString().toUpperCase()}'),
            const SizedBox(height: 8),
            _approvedItem('Tanggal Diproses',
              processedAt != null ? DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(processedAt) : '-'),
          ])),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _approvedItemLarge('Jumlah Dikembalikan', FormatHelper.formatCurrency(refundAmount)),
            const SizedBox(height: 8),
            _approvedItem('Rekening Tujuan', cancel['refund_account_number']?.toString() ?? '-'),
          ])),
        ]),

        if (refundProof != null && refundProof.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Bukti Transfer dari Admin:',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF166534), fontFamily: 'Inter')),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(FormatHelper.imageUrl(refundProof),
              width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 120, color: const Color(0xFFD1FAE5),
                child: const Center(child: Icon(Icons.image_not_supported_outlined, color: Color(0xFF16A34A), size: 36)))),
          ),
        ],

        if (adminNotes != null && adminNotes.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(8)),
            child: Text('Catatan Admin: $adminNotes',
              style: const TextStyle(fontSize: 12, color: Color(0xFF166534), fontFamily: 'Inter')),
          ),
        ],
      ]),
    );
  }

  Widget _approvedItem(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF4ADE80), fontFamily: 'Inter')),
    const SizedBox(height: 2),
    Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF166534), fontFamily: 'Inter')),
  ]);

  Widget _approvedItemLarge(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF4ADE80), fontFamily: 'Inter')),
    const SizedBox(height: 2),
    Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF166534), fontFamily: 'Inter')),
  ]);

  // ── PENDING CARD ───────────────────────────────────────────
  Widget _buildPendingCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(16),
        border: Border(left: const BorderSide(color: Color(0xFFF59E0B), width: 4)),
      ),
      child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.access_time_rounded, color: Color(0xFFB45309), size: 20),
        SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Menunggu Proses Admin',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFFB45309), fontFamily: 'Inter')),
          SizedBox(height: 6),
          Text('Permintaan pembatalan Anda sedang ditinjau oleh admin. Dana DP akan dikembalikan ke rekening yang Anda cantumkan dalam 1-3 hari kerja setelah disetujui.',
            style: TextStyle(fontSize: 13, color: Color(0xFF92400E), fontFamily: 'Inter', height: 1.5)),
        ])),
      ]),
    );
  }

  // ── REJECTED CARD ──────────────────────────────────────────
  Widget _buildRejectedCard(Map cancel) {
    final adminNotes = cancel['admin_notes'] as String?;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(16),
        border: Border(left: const BorderSide(color: Color(0xFFDC2626), width: 4)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.cancel_outlined, color: Color(0xFFDC2626), size: 20),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Pembatalan Ditolak',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFFDC2626), fontFamily: 'Inter')),
          const SizedBox(height: 6),
          if (adminNotes != null && adminNotes.isNotEmpty) ...[
            Text('Alasan: $adminNotes',
              style: const TextStyle(fontSize: 13, color: Color(0xFF991B1B), fontFamily: 'Inter', height: 1.4)),
            const SizedBox(height: 6),
          ],
          const Text('Mohon hubungi admin untuk informasi lebih lanjut.',
            style: TextStyle(fontSize: 13, color: Color(0xFF991B1B), fontFamily: 'Inter')),
        ])),
      ]),
    );
  }

  // ── HELPERS ────────────────────────────────────────────────
  Widget _detailItem(String label, String value, {Color? valueColor, bool valueLarge = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
      const SizedBox(height: 2),
      Text(value, style: TextStyle(
        fontSize: valueLarge ? 18 : 13,
        fontWeight: FontWeight.w700,
        color: valueColor ?? const Color(0xFF1E293B),
        fontFamily: 'Inter',
      )),
    ]);
  }

  DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }
}