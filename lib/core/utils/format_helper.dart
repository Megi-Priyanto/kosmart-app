import 'package:intl/intl.dart';

class FormatHelper {
  // ── Storage URL ───────────────────────────────────────────────────────────
  static const String _storageUrl = 'http://10.0.2.2:8000/storage';
  // HP Fisik : 'http://192.168.1.72:8000/storage'
  // Web      : 'http://localhost:8000/storage'

  // ── Convert path ke full URL gambar ──────────────────────────────────────
  static String imageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path; // sudah full URL
    final clean = path.startsWith('/') ? path.substring(1) : path;
    return '$_storageUrl/$clean';
  }

  // ── Currency ──────────────────────────────────────────────────────────────
  static String formatCurrency(dynamic amount) {
    try {
      final num value = amount is num ? amount : num.parse(amount.toString());
      return 'Rp ${NumberFormat('#,###', 'id_ID').format(value)}';
    } catch (_) {
      return 'Rp 0';
    }
  }

  // ── Date ──────────────────────────────────────────────────────────────────
  static String formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy', 'id_ID').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  static String formatDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  static String getMonthName(int month) {
    const months = [
      'Januari','Februari','Maret','April','Mei','Juni',
      'Juli','Agustus','September','Oktober','November','Desember',
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }

  static String formatMonth(int month, int year) {
    return '${getMonthName(month)} $year';
  }
}