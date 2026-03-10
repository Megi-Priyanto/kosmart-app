import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/user_service.dart';
import '../../../core/utils/format_helper.dart';
import '../../../shared/widgets/app_widgets.dart';

class BookingCreateScreen extends StatefulWidget {
  final Map<String, dynamic> room;
  const BookingCreateScreen({super.key, required this.room});

  @override
  State<BookingCreateScreen> createState() => _BookingCreateScreenState();
}

class _BookingCreateScreenState extends State<BookingCreateScreen> {
  DateTime? _startDate;
  String _paymentMethod = '';
  String? _paymentSubMethod;
  File? _depositProof;
  bool _agreed = false;
  bool _isSubmitting = false;
  String? _errorMsg;
  Map<String, dynamic>? _bookingData;
  bool _isLoading = true;
  bool _showPaymentModal = false;

  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadBookingData();
  }

  Future<void> _loadBookingData() async {
    final result = await UserService.getBookingCreate(widget.room['id']);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success'] == true) _bookingData = result['data'];
    });
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _depositProof = File(picked.path));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 3)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (_, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _submit() async {
    if (_startDate == null) { setState(() => _errorMsg = 'Pilih tanggal mulai sewa'); return; }
    if (_paymentMethod.isEmpty) { setState(() => _errorMsg = 'Pilih metode pembayaran terlebih dahulu'); return; }
    if (_paymentMethod != 'qris' && _paymentSubMethod == null) { setState(() => _errorMsg = 'Pilih sub-metode pembayaran'); return; }
    if (_depositProof == null) { setState(() => _errorMsg = 'Upload bukti pembayaran DP'); return; }
    if (!_agreed) { setState(() => _errorMsg = 'Setujui syarat dan ketentuan terlebih dahulu'); return; }

    setState(() { _isSubmitting = true; _errorMsg = null; });

    final result = await UserService.storeBooking(
      roomId: widget.room['id'],
      startDate: DateFormat('yyyy-MM-dd').format(_startDate!),
      paymentMethod: _paymentMethod,
      paymentSubMethod: _paymentSubMethod,
      depositProof: _depositProof!.path,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result['success'] == true) {
      _showSuccessDialog();
    } else {
      setState(() => _errorMsg = result['message'] ?? 'Terjadi kesalahan');
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(28),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(40)),
            child: const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 44)),
          const SizedBox(height: 16),
          const Text('Booking Berhasil!',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, fontFamily: 'Inter', color: Color(0xFF1E293B))),
          const SizedBox(height: 8),
          const Text('Kamar telah direservasi.\nMenunggu konfirmasi admin.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontFamily: 'Inter', height: 1.5)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () { Navigator.pop(context); Navigator.pushNamedAndRemoveUntil(context, '/main', (_) => false); },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0),
              child: const Text('Ke Dashboard', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Inter'))),
          ),
        ]),
      ),
    );
  }

  Map<String, dynamic> get _paymentMethods => {
    'manual_transfer': {
      'label': 'Transfer Bank',
      'options': {
        'bca': {'name': 'BCA', 'account': '1234567890', 'holder': 'KosSmart'},
        'bni': {'name': 'BNI', 'account': '0987654321', 'holder': 'KosSmart'},
        'mandiri': {'name': 'Mandiri', 'account': '1122334455', 'holder': 'KosSmart'},
      }
    },
    'e_wallet': {
      'label': 'E-Wallet',
      'options': {
        'dana': {'name': 'DANA', 'account': '081234567890', 'holder': 'KosSmart'},
        'ovo': {'name': 'OVO', 'account': '081234567890', 'holder': 'KosSmart'},
        'gopay': {'name': 'GoPay', 'account': '081234567890', 'holder': 'KosSmart'},
      }
    },
    'qris': {'label': 'QRIS'},
  };

  String _getAccountNumber() {
    if (_paymentMethod.isEmpty || _paymentSubMethod == null) return '';
    final opts = _paymentMethods[_paymentMethod]?['options'];
    return opts?[_paymentSubMethod]?['account'] ?? '';
  }

  String _getAccountHolder() {
    if (_paymentMethod.isEmpty || _paymentSubMethod == null) return '';
    final opts = _paymentMethods[_paymentMethod]?['options'];
    return opts?[_paymentSubMethod]?['holder'] ?? '';
  }

  String _getSubMethodLabel() => _paymentSubMethod?.toUpperCase() ?? '';

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final price = double.tryParse(room['price'].toString()) ?? 0.0;
    final depositAmount = _bookingData?['deposit_amount'] ?? price * 0.5;
    final roomImages = room['images'];
    final String? fotoUrl = (roomImages is List && roomImages.isNotEmpty)
        ? FormatHelper.imageUrl(roomImages.first as String?)
        : FormatHelper.imageUrl(room['foto'] as String?);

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
        title: Text('Booking Kamar ${room['room_number'] ?? ''}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE2E8F0)),
        ),
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Memuat data booking...')
          : Stack(children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // 1. Header Gradient Card
                  _buildRoomHeaderCard(room, price, depositAmount, fotoUrl),
                  const SizedBox(height: 16),
                  // 2. Form Card
                  _buildFormCard(depositAmount),
                  const SizedBox(height: 16),
                  // 3. Summary Card
                  _buildSummaryCard(room, price, depositAmount),
                  const SizedBox(height: 16),
                  // 4. Help Card
                  _buildHelpCard(room),
                ]),
              ),
              if (_showPaymentModal) _buildPaymentModal(),
            ]),
    );
  }

  // ─────────────────────────────────────────────────────────
  // 1. ROOM HEADER — gradient amber→orange (persis web)
  // ─────────────────────────────────────────────────────────
  Widget _buildRoomHeaderCard(Map room, double price, dynamic depositAmount, String? fotoUrl) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: const Color(0xFFF59E0B).withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Kamar ${room['room_number'] ?? ''}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Inter')),
          const SizedBox(height: 4),
          Text('${room['floor'] ?? ''} • ${room['size'] ?? ''} m²',
            style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.85), fontFamily: 'Inter')),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Harga Sewa/Bulan', style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.85), fontFamily: 'Inter')),
              Text(FormatHelper.formatCurrency(price),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Inter')),
            ])),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('DP (50%)', style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.85), fontFamily: 'Inter')),
              Text(FormatHelper.formatCurrency(depositAmount),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Inter')),
            ])),
          ]),
        ])),
        const SizedBox(width: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: fotoUrl != null && fotoUrl.isNotEmpty
              ? Image.network(fotoUrl, width: 80, height: 80, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _roomPlaceholder())
              : _roomPlaceholder(),
        ),
      ]),
    );
  }

  Widget _roomPlaceholder() => Container(
    width: 80, height: 80,
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
    child: const Icon(Icons.meeting_room_rounded, color: Colors.white, size: 32),
  );

  // ─────────────────────────────────────────────────────────
  // 2. FORM CARD (card putih + header/footer abu-abu)
  // ─────────────────────────────────────────────────────────
  Widget _buildFormCard(dynamic depositAmount) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(children: [
        // Header
        _cardSectionHeader(
          'Form Booking',
          'Lengkapi data booking dan upload bukti pembayaran DP',
          top: true,
        ),
        // Body
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Error
            if (_errorMsg != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Row(children: [
                  const Icon(Icons.error_outline_rounded, size: 16, color: Color(0xFFDC2626)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_errorMsg!,
                    style: const TextStyle(fontSize: 13, color: Color(0xFFDC2626), fontFamily: 'Inter'))),
                ]),
              ),
              const SizedBox(height: 16),
            ],

            // Tanggal Mulai
            _fieldLabel(Icons.calendar_month_outlined, 'Tanggal Mulai Sewa'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _startDate != null ? AppColors.primary : const Color(0xFFE2E8F0),
                    width: _startDate != null ? 1.5 : 1),
                ),
                child: Row(children: [
                  Icon(Icons.calendar_today_outlined,
                    color: _startDate != null ? AppColors.primary : const Color(0xFF94A3B8), size: 18),
                  const SizedBox(width: 10),
                  Text(
                    _startDate != null
                        ? DateFormat('dd MMMM yyyy', 'id_ID').format(_startDate!)
                        : 'Pilih tanggal mulai sewa',
                    style: TextStyle(fontSize: 14, fontFamily: 'Inter',
                      color: _startDate != null ? const Color(0xFF1E293B) : const Color(0xFF94A3B8)),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1), size: 20),
                ]),
              ),
            ),
            const SizedBox(height: 20),

            // Metode Pembayaran
            _fieldLabel(Icons.account_balance_wallet_outlined, 'Metode Pembayaran DP'),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => setState(() => _showPaymentModal = true),
                icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                label: Text(
                  _paymentMethod.isNotEmpty ? 'Ubah Metode Pembayaran' : 'Pilih Metode Pembayaran',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0),
              ),
            ),

            if (_paymentMethod.isNotEmpty) ...[
              const SizedBox(height: 12),
              if (_paymentMethod == 'qris') _buildQrisInfo(depositAmount)
              else _buildTransferInfo(depositAmount),
            ],

            const SizedBox(height: 20),

            // Upload Bukti (hanya muncul jika metode sudah dipilih)
            if (_paymentMethod.isNotEmpty) ...[
              const Text('Upload Bukti Pembayaran',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569), fontFamily: 'Inter')),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150, width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _depositProof != null ? AppColors.primary : const Color(0xFFE2E8F0),
                      width: _depositProof != null ? 1.5 : 1),
                  ),
                  child: _depositProof != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Image.file(_depositProof!, fit: BoxFit.cover, width: double.infinity))
                      : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(Icons.cloud_upload_outlined, size: 40, color: Color(0xFF94A3B8)),
                          const SizedBox(height: 8),
                          const Text('Klik untuk upload bukti transfer',
                            style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontFamily: 'Inter')),
                          const SizedBox(height: 2),
                          const Text('Format: JPG, PNG (Max. 2MB)',
                            style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
                        ]),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Agreement (mirip web)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: 20, height: 20,
                  child: Checkbox(
                    value: _agreed,
                    onChanged: (v) => setState(() => _agreed = v ?? false),
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Text('Saya telah membaca dan menyetujui syarat & ketentuan',
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontFamily: 'Inter', height: 1.4)),
                  ),
                ),
              ]),
            ),
          ]),
        ),
        // Footer
        _cardSectionFooter(
          child: Column(children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _paymentMethod.isNotEmpty && !_isSubmitting ? _submit : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _paymentMethod.isNotEmpty ? AppColors.primary : const Color(0xFFCBD5E1),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFCBD5E1),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0),
                child: _isSubmitting
                    ? const SizedBox(height: 18, width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Konfirmasi Booking',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Dengan klik tombol di atas, Anda menyetujui syarat & ketentuan yang berlaku',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
          ]),
        ),
      ]),
    );
  }

  // Card info transfer/e-wallet (amber gradient, mirip web)
  Widget _buildTransferInfo(dynamic depositAmount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFBEB), Color(0xFFFFF7ED)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Transfer ke:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 10),
        _transferRow(_paymentMethod == 'manual_transfer' ? 'Bank:' : 'E-Wallet:', _getSubMethodLabel()),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: _transferRow(_paymentMethod == 'manual_transfer' ? 'No. Rekening:' : 'Nomor:', _getAccountNumber())),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: _getAccountNumber()));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('✓ Berhasil disalin!'), duration: Duration(seconds: 1),
                backgroundColor: Color(0xFF16A34A)));
            },
            child: const Icon(Icons.copy_rounded, size: 16, color: Color(0xFFF59E0B)),
          ),
        ]),
        const SizedBox(height: 6),
        _transferRow('Atas Nama:', _getAccountHolder()),
        const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(color: Color(0xFFFDE68A), height: 1)),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Jumlah DP:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontFamily: 'Inter')),
          Text(FormatHelper.formatCurrency(depositAmount),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFFF59E0B), fontFamily: 'Inter')),
        ]),
      ]),
    );
  }

  Widget _transferRow(String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontFamily: 'Inter')),
      Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
    ],
  );

  Widget _buildQrisInfo(dynamic depositAmount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: Column(children: [
        const Text('Scan QR Code untuk Pembayaran',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 12),
        Container(
          width: 180, height: 180,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12)]),
          child: const Icon(Icons.qr_code_2_rounded, size: 120, color: Color(0xFF1E293B)),
        ),
        const SizedBox(height: 10),
        Text(FormatHelper.formatCurrency(depositAmount),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFFF59E0B), fontFamily: 'Inter')),
        const SizedBox(height: 4),
        const Text('Scan dengan aplikasi pembayaran favorit Anda',
          style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
      ]),
    );
  }

  // ─────────────────────────────────────────────────────────
  // 3. RINGKASAN BOOKING (sidebar web → card di mobile)
  // ─────────────────────────────────────────────────────────
  Widget _buildSummaryCard(Map room, double price, dynamic depositAmount) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Ringkasan Booking',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 14),
        _summaryRow('Kamar', room['room_number']?.toString() ?? '-'),
        const SizedBox(height: 8),
        _summaryRow('Harga/Bulan', FormatHelper.formatCurrency(price)),
        const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(color: Color(0xFFE2E8F0), height: 1)),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('DP (50%)', style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontFamily: 'Inter')),
          Text(FormatHelper.formatCurrency(depositAmount),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFFF59E0B), fontFamily: 'Inter')),
        ]),
      ]),
    );
  }

  Widget _summaryRow(String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontFamily: 'Inter')),
      Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
    ],
  );

  // ─────────────────────────────────────────────────────────
  // 4. BANTUAN CARD (amber-50 border, mirip web)
  // ─────────────────────────────────────────────────────────
  Widget _buildHelpCard(Map room) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.help_outline_rounded, color: Color(0xFFF59E0B), size: 20),
          SizedBox(width: 8),
          Text('Butuh Bantuan?',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
        ]),
        const SizedBox(height: 8),
        const Text('Jika ada pertanyaan seputar booking, hubungi kami:',
          style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontFamily: 'Inter', height: 1.4)),
        const SizedBox(height: 12),
        _helpContactRow(Icons.phone_outlined, '081234567890', const Color(0xFF2563EB)),
        const SizedBox(height: 8),
        _helpContactRow(Icons.chat_outlined, 'WhatsApp: 081234567890', const Color(0xFF16A34A)),
      ]),
    );
  }

  Widget _helpContactRow(IconData icon, String text, Color color) => Row(children: [
    Icon(icon, size: 16, color: color),
    const SizedBox(width: 8),
    Text(text, style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w500, fontFamily: 'Inter')),
  ]);

  // ─────────────────────────────────────────────────────────
  // PAYMENT MODAL (mirip modal overlay web)
  // ─────────────────────────────────────────────────────────
  Widget _buildPaymentModal() {
    return GestureDetector(
      onTap: () => setState(() => _showPaymentModal = false),
      child: Container(
        color: Colors.black54,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
              decoration: const BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.all(Radius.circular(20))),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                // Modal Header
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 16),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0)))),
                  child: Row(children: [
                    const Expanded(
                      child: Text('Pilih Metode Pembayaran',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter'))),
                    IconButton(
                      onPressed: () => setState(() => _showPaymentModal = false),
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                      visualDensity: VisualDensity.compact),
                  ]),
                ),
                // Modal Body
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      _modalSection('Transfer Bank', [
                        _modalOption('bca', 'BCA', '1234567890', 'manual_transfer'),
                        _modalOption('bni', 'BNI', '0987654321', 'manual_transfer'),
                        _modalOption('mandiri', 'Mandiri', '1122334455', 'manual_transfer'),
                      ]),
                      const SizedBox(height: 12),
                      _modalSection('E-Wallet', [
                        _modalOption('dana', 'DANA', '081234567890', 'e_wallet'),
                        _modalOption('ovo', 'OVO', '081234567890', 'e_wallet'),
                        _modalOption('gopay', 'GoPay', '081234567890', 'e_wallet'),
                      ]),
                      const SizedBox(height: 12),
                      _modalSection('QRIS', [_modalQris()]),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _modalSection(String title, List<Widget> children) => Container(
    decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE2E8F0)), borderRadius: BorderRadius.circular(12)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter'))),
      ...children,
    ]),
  );

  Widget _modalOption(String key, String name, String account, String method) {
    final isSelected = _paymentSubMethod == key && _paymentMethod == method;
    return GestureDetector(
      onTap: () => setState(() { _paymentMethod = method; _paymentSubMethod = key; _showPaymentModal = false; }),
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFFBEB) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0), width: isSelected ? 2 : 1)),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B), fontFamily: 'Inter')),
            Text(account, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
          ])),
          if (isSelected) const Icon(Icons.check_circle_rounded, color: Color(0xFFF59E0B), size: 20),
        ]),
      ),
    );
  }

  Widget _modalQris() {
    final isSelected = _paymentMethod == 'qris';
    return GestureDetector(
      onTap: () => setState(() { _paymentMethod = 'qris'; _paymentSubMethod = 'qris'; _showPaymentModal = false; }),
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFFBEB) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0), width: isSelected ? 2 : 1)),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFFF59E0B), size: 22)),
          const SizedBox(width: 12),
          const Expanded(child: Text('QRIS (All Payment)',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B), fontFamily: 'Inter'))),
          if (isSelected) const Icon(Icons.check_circle_rounded, color: Color(0xFFF59E0B), size: 20),
        ]),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────
  Widget _fieldLabel(IconData icon, String text) => Row(children: [
    Icon(icon, size: 16, color: AppColors.primary),
    const SizedBox(width: 6),
    Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569), fontFamily: 'Inter')),
  ]);

  Widget _cardSectionHeader(String title, String subtitle, {bool top = false}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFC),
      borderRadius: top ? const BorderRadius.vertical(top: Radius.circular(16)) : BorderRadius.zero,
      border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B), fontFamily: 'Inter')),
      const SizedBox(height: 2),
      Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
    ]),
  );

  Widget _cardSectionFooter({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
    decoration: const BoxDecoration(
      color: Color(0xFFF8FAFC),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
    ),
    child: child,
  );
}