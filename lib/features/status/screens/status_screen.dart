import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/user_service.dart';
import '../../../core/utils/format_helper.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../booking/screens/booking_status_screen.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  Map<String, dynamic>? _bookingData;
  bool _isLoadingBooking = true;

  Map<String, dynamic>? _billingData;
  bool _isLoadingBilling = true;

  Map<String, dynamic>? _checkoutData;
  bool _isLoadingCheckout = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadBooking();
    _loadBilling();
    _loadCheckout();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBooking() async {
    setState(() => _isLoadingBooking = true);
    final result = await UserService.getStatusBooking();
    if (!mounted) return;
    setState(() {
      _isLoadingBooking = false;
      if (result['success'] == true) _bookingData = result['data'];
    });
  }

  Future<void> _loadBilling() async {
    setState(() => _isLoadingBilling = true);
    final result = await UserService.getStatusBilling();
    if (!mounted) return;
    setState(() {
      _isLoadingBilling = false;
      if (result['success'] == true) _billingData = result['data'];
    });
  }

  Future<void> _loadCheckout() async {
    setState(() => _isLoadingCheckout = true);
    final result = await UserService.getStatusCheckout();
    if (!mounted) return;
    setState(() {
      _isLoadingCheckout = false;
      if (result['success'] == true) _checkoutData = result['data'];
    });
  }

  // ── Safe cast helpers — FIX utama untuk error "List is not Map" ───────────
  // API Laravel groupBy() bisa return Map<String, List<dynamic>>.
  // Dart tidak bisa langsung cast ke Map<String, List<Map<...>>>, harus manual.
  Map<String, List<Map<String, dynamic>>> _safeGroupedMap(dynamic raw) {
    if (raw == null) return {};
    final result = <String, List<Map<String, dynamic>>>{};
    if (raw is Map) {
      raw.forEach((key, value) {
        final k = key?.toString() ?? '';
        if (value is List) {
          result[k] = value
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      });
    }
    return result;
  }

  Map<String, dynamic> _safeMap(dynamic raw) {
    if (raw == null) return {};
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Status & Riwayat',
          style: TextStyle(
            fontSize: 18, fontWeight: FontWeight.w800,
            color: AppColors.textPrimary, fontFamily: 'Inter',
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              indicatorWeight: 2.5,
              labelStyle: const TextStyle(
                fontFamily: 'Inter', fontWeight: FontWeight.w700, fontSize: 13),
              unselectedLabelStyle: const TextStyle(
                fontFamily: 'Inter', fontWeight: FontWeight.w500, fontSize: 13),
              tabs: const [
                Tab(text: 'Booking'),
                Tab(text: 'Tagihan'),
                Tab(text: 'Checkout'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          RefreshIndicator(
            onRefresh: _loadBooking,
            color: AppColors.primary,
            child: _isLoadingBooking
                ? const LoadingWidget()
                : _buildBookingTab(),
          ),
          RefreshIndicator(
            onRefresh: _loadBilling,
            color: AppColors.primary,
            child: _isLoadingBilling
                ? const LoadingWidget()
                : _buildBillingTab(),
          ),
          RefreshIndicator(
            onRefresh: _loadCheckout,
            color: AppColors.primary,
            child: _isLoadingCheckout
                ? const LoadingWidget()
                : _buildCheckoutTab(),
          ),
        ],
      ),
    );
  }

  // ── Tab Booking ───────────────────────────────────────────────────────────
  Widget _buildBookingTab() {
    if (_bookingData == null) {
      return const EmptyState(title: 'Gagal memuat data', icon: Icons.error_outline);
    }

    final currentBooking = _bookingData!['current_booking'];
    final historyGrouped = _safeGroupedMap(_bookingData!['history_bookings']);

    if (currentBooking == null && historyGrouped.isEmpty) {
      return ListView(children: const [
        EmptyState(
          title: 'Belum ada riwayat booking',
          icon: Icons.bookmark_border_outlined,
          subtitle: 'Booking kamar pertama Anda sekarang!',
        ),
      ]);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        if (currentBooking != null) ...[
          _SectionLabel(label: 'Booking Aktif'),
          const SizedBox(height: 10),
          _BookingCard(rent: _safeMap(currentBooking), isHighlight: true),
          const SizedBox(height: 24),
        ],
        if (historyGrouped.isNotEmpty) ...[
          _SectionLabel(label: 'Riwayat Booking'),
          const SizedBox(height: 10),
          ...historyGrouped.entries.expand((e) => [
            _MonthDivider(month: e.key),
            ...e.value.map((r) => _BookingCard(rent: r)),
          ]),
        ],
      ],
    );
  }

  // ── Tab Tagihan ───────────────────────────────────────────────────────────
  Widget _buildBillingTab() {
    if (_billingData == null) {
      return const EmptyState(title: 'Gagal memuat data', icon: Icons.error_outline);
    }

    final billingGrouped = _safeGroupedMap(_billingData!['billing_grouped']);

    if (billingGrouped.isEmpty) {
      return ListView(children: const [
        EmptyState(
          title: 'Belum ada tagihan',
          icon: Icons.receipt_long_outlined,
          subtitle: 'Tagihan muncul setelah booking disetujui',
        ),
      ]);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: billingGrouped.entries.expand((e) => [
        _MonthDivider(month: 'Tagihan ${e.key}'),
        ...e.value.map((b) => _BillingCard(billing: b)),
      ]).toList(),
    );
  }

  // ── Tab Checkout ──────────────────────────────────────────────────────────
  Widget _buildCheckoutTab() {
    if (_checkoutData == null) {
      return const EmptyState(title: 'Gagal memuat data', icon: Icons.error_outline);
    }

    final checkoutGroups = _safeGroupedMap(_checkoutData!['checkout_groups']);

    if (checkoutGroups.isEmpty) {
      return ListView(children: const [
        EmptyState(
          title: 'Belum ada riwayat checkout',
          icon: Icons.logout_outlined,
          subtitle: 'Riwayat checkout akan muncul di sini',
        ),
      ]);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: checkoutGroups.entries.expand((e) => [
        _MonthDivider(month: e.key),
        ...e.value.map((r) => _CheckoutCard(rent: r)),
      ]).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED LAYOUT WIDGETS
// ─────────────────────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});
  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      fontSize: 15, fontWeight: FontWeight.w800,
      color: AppColors.textPrimary, fontFamily: 'Inter',
    ),
  );
}

class _MonthDivider extends StatelessWidget {
  final String month;
  const _MonthDivider({required this.month});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 10),
    child: Row(children: [
      Text(
        month.toUpperCase(),
        style: const TextStyle(
          fontSize: 11, fontWeight: FontWeight.w700,
          color: AppColors.textTertiary, fontFamily: 'Inter', letterSpacing: 0.8,
        ),
      ),
      const SizedBox(width: 10),
      const Expanded(child: Divider(color: AppColors.border, height: 1)),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// BOOKING CARD
// Mirror: partials/booking-card.blade.php
// ─────────────────────────────────────────────────────────────────────────────
class _BookingCard extends StatelessWidget {
  final Map<String, dynamic> rent;
  final bool isHighlight;
  const _BookingCard({required this.rent, this.isHighlight = false});

  @override
  Widget build(BuildContext context) {
    final status = (rent['status'] ?? '').toString().toLowerCase();
    final room = rent['room'] as Map? ?? {};
    final kos  = room['kos']  as Map? ?? {};

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _borderColor(status),
          width: isHighlight ? 1.5 : 1,
        ),
        boxShadow: isHighlight ? AppColors.cardShadow : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(children: [
            _StatusIcon(status: status),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Kamar ${room['room_number'] ?? '-'}',
                style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary, fontFamily: 'Inter')),
              if ((kos['nama_kos'] ?? '').toString().isNotEmpty)
                Text(kos['nama_kos'].toString(),
                  style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary, fontFamily: 'Inter')),
            ])),
            StatusBadge(status: status),
          ]),

          const SizedBox(height: 14),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 14),

          // Info grid
          Row(children: [
            Expanded(child: _InfoItem(
              label: 'Tanggal Booking',
              value: FormatHelper.formatDate(rent['created_at']?.toString()),
              icon: Icons.calendar_today_outlined,
            )),
            Expanded(child: _InfoItem(
              label: 'Mulai Sewa',
              value: FormatHelper.formatDate(rent['start_date']?.toString()),
              icon: Icons.play_circle_outline,
            )),
          ]),

          if (rent['end_date'] != null) ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _InfoItem(
                label: 'Akhir Sewa',
                value: FormatHelper.formatDate(rent['end_date']?.toString()),
                icon: Icons.stop_circle_outlined,
              )),
              Expanded(child: _InfoItem(
                label: 'Sewa/Bulan',
                value: FormatHelper.formatCurrency(rent['monthly_rent'] ?? 0),
                icon: Icons.payments_outlined,
              )),
            ]),
          ],

          // Tipe kamar chip
          if ((room['type'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Lantai ${room['floor'] ?? '-'}  ·  ${room['type'] ?? ''}',
                style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary, fontFamily: 'Inter',
                ),
              ),
            ),
          ],

          // ── Tombol Lihat Detail (mirror web: "Lihat Detail >") ──
          const SizedBox(height: 14),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookingStatusScreen(rent: rent),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.4)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(
                    'Lihat Detail',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _borderColor(status) == AppColors.border
                          ? AppColors.primary
                          : _borderColor(status),
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 11,
                    color: _borderColor(status) == AppColors.border
                        ? AppColors.primary
                        : _borderColor(status),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Color _borderColor(String s) {
    switch (s) {
      case 'pending':              return const Color(0xFFF59E0B);
      case 'active': case 'approved': return const Color(0xFF22C55E);
      case 'checked_out': case 'completed': return const Color(0xFF3B82F6);
      case 'expired':              return const Color(0xFF94A3B8);
      case 'cancelled':            return const Color(0xFFF87171);
      default:                     return AppColors.border;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BILLING CARD
// Mirror: partials/billing-card.blade.php
// ─────────────────────────────────────────────────────────────────────────────
class _BillingCard extends StatelessWidget {
  final Map<String, dynamic> billing;
  const _BillingCard({required this.billing});

  @override
  Widget build(BuildContext context) {
    final rawStatus     = (billing['status'] ?? '').toString().toLowerCase();
    final isOverdue     = billing['is_overdue'] == true;
    final latestPayment = billing['latest_payment'] as Map? ?? {};
    final paymentStatus = (latestPayment['status'] ?? '').toString().toLowerCase();

    // Kalkulasi dynamic_status (mirror blade)
    String displayStatus = rawStatus;
    if (isOverdue && rawStatus == 'unpaid') displayStatus = 'overdue';
    if (paymentStatus == 'pending')  displayStatus = 'pending';
    if (paymentStatus == 'rejected') displayStatus = 'rejected';

    final room = billing['room'] as Map? ?? {};
    final kos  = room['kos']  as Map? ?? {};

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor(displayStatus)),
        boxShadow: AppColors.cardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(children: [
            _BillingIcon(status: displayStatus),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Kamar ${room['room_number'] ?? '-'}',
                style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary, fontFamily: 'Inter')),
              if ((kos['nama_kos'] ?? '').toString().isNotEmpty)
                Text(kos['nama_kos'].toString(),
                  style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary, fontFamily: 'Inter')),
            ])),
            _BillingBadge(status: displayStatus),
          ]),

          const SizedBox(height: 14),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 14),

          // Total & periode
          Row(children: [
            Expanded(child: _InfoItem(
              label: 'Periode',
              value: FormatHelper.formatMonth(
                billing['billing_month'] ?? 1,
                billing['billing_year'] ?? 0,
              ),
              icon: Icons.calendar_month_outlined,
            )),
            Expanded(child: _InfoItem(
              label: 'Total Tagihan',
              value: FormatHelper.formatCurrency(billing['total_amount'] ?? 0),
              icon: Icons.payments_outlined,
            )),
          ]),

          if (billing['due_date'] != null) ...[
            const SizedBox(height: 10),
            _InfoItem(
              label: isOverdue ? 'Jatuh Tempo (Terlambat)' : 'Jatuh Tempo',
              value: FormatHelper.formatDate(billing['due_date']?.toString()),
              icon: Icons.event_outlined,
              valueColor: isOverdue ? AppColors.error : null,
            ),
          ],

          if ((latestPayment['payment_method'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(8)),
              child: Text(
                latestPayment['payment_method'].toString().toUpperCase(),
                style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary, fontFamily: 'Inter',
                ),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  Color _borderColor(String s) {
    switch (s) {
      case 'paid':    return const Color(0xFF22C55E);
      case 'pending': return const Color(0xFFF59E0B);
      default:        return const Color(0xFFF87171);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CHECKOUT CARD
// Mirror: partials/checkout-card — status checkout_requested/completed/checkout_rejected/expired
// ─────────────────────────────────────────────────────────────────────────────
class _CheckoutCard extends StatelessWidget {
  final Map<String, dynamic> rent;
  const _CheckoutCard({required this.rent});

  @override
  Widget build(BuildContext context) {
    final status = (rent['status'] ?? '').toString().toLowerCase();
    final room = rent['room'] as Map? ?? {};
    final kos  = room['kos']  as Map? ?? {};

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor(status)),
        boxShadow: AppColors.cardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(children: [
            _CheckoutIcon(status: status),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Kamar ${room['room_number'] ?? '-'}',
                style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary, fontFamily: 'Inter')),
              if ((kos['nama_kos'] ?? '').toString().isNotEmpty)
                Text(kos['nama_kos'].toString(),
                  style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary, fontFamily: 'Inter')),
            ])),
            _CheckoutBadge(status: status),
          ]),

          const SizedBox(height: 14),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 14),

          _InfoItem(
            label: 'Periode Sewa',
            value:
              '${FormatHelper.formatDate(rent['start_date']?.toString())} '
              '– ${FormatHelper.formatDate(rent['end_date']?.toString())}',
            icon: Icons.date_range_outlined,
          ),

          if (rent['checkout_request_date'] != null) ...[
            const SizedBox(height: 10),
            _InfoItem(
              label: 'Tgl Permintaan Checkout',
              value: FormatHelper.formatDate(rent['checkout_request_date']?.toString()),
              icon: Icons.logout_outlined,
            ),
          ],

          if (rent['updated_at'] != null) ...[
            const SizedBox(height: 10),
            _InfoItem(
              label: 'Terakhir Diperbarui',
              value: FormatHelper.formatDateTime(rent['updated_at']?.toString()),
              icon: Icons.update_outlined,
            ),
          ],
        ]),
      ),
    );
  }

  Color _borderColor(String s) {
    switch (s) {
      case 'checkout_requested': return const Color(0xFFF59E0B);
      case 'completed':          return const Color(0xFF22C55E);
      case 'checkout_rejected':  return const Color(0xFFF87171);
      default:                   return const Color(0xFF94A3B8);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ICON CONTAINERS
// ─────────────────────────────────────────────────────────────────────────────
class _StatusIcon extends StatelessWidget {
  final String status;
  const _StatusIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg; Color ic; IconData icon;
    switch (status) {
      case 'pending':
        bg = const Color(0xFFFFFBEB); ic = const Color(0xFFF59E0B);
        icon = Icons.hourglass_top_outlined; break;
      case 'active': case 'approved':
        bg = const Color(0xFFF0FDF4); ic = const Color(0xFF16A34A);
        icon = Icons.check_circle_outline; break;
      case 'completed': case 'checked_out':
        bg = const Color(0xFFEFF6FF); ic = const Color(0xFF3B82F6);
        icon = Icons.task_alt_outlined; break;
      case 'expired':
        bg = AppColors.surfaceVariant; ic = AppColors.textTertiary;
        icon = Icons.timer_off_outlined; break;
      case 'cancelled':
        bg = const Color(0xFFFEF2F2); ic = const Color(0xFFEF4444);
        icon = Icons.cancel_outlined; break;
      default:
        bg = AppColors.surfaceVariant; ic = AppColors.textSecondary;
        icon = Icons.meeting_room_outlined;
    }
    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: ic, size: 20),
    );
  }
}

class _BillingIcon extends StatelessWidget {
  final String status;
  const _BillingIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg; Color ic;
    switch (status) {
      case 'paid':    bg = const Color(0xFFF0FDF4); ic = const Color(0xFF16A34A); break;
      case 'pending': bg = const Color(0xFFFFFBEB); ic = const Color(0xFFF59E0B); break;
      default:        bg = const Color(0xFFFEF2F2); ic = const Color(0xFFEF4444);
    }
    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Icon(Icons.receipt_long_outlined, color: ic, size: 20),
    );
  }
}

class _CheckoutIcon extends StatelessWidget {
  final String status;
  const _CheckoutIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg; Color ic; IconData icon;
    switch (status) {
      case 'checkout_requested':
        bg = const Color(0xFFFFFBEB); ic = const Color(0xFFF59E0B);
        icon = Icons.pending_outlined; break;
      case 'completed':
        bg = const Color(0xFFF0FDF4); ic = const Color(0xFF16A34A);
        icon = Icons.check_circle_outline; break;
      case 'checkout_rejected':
        bg = const Color(0xFFFEF2F2); ic = const Color(0xFFEF4444);
        icon = Icons.cancel_outlined; break;
      default:
        bg = AppColors.surfaceVariant; ic = AppColors.textTertiary;
        icon = Icons.logout_outlined;
    }
    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: ic, size: 20),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BADGE WIDGETS
// ─────────────────────────────────────────────────────────────────────────────
class _BillingBadge extends StatelessWidget {
  final String status;
  const _BillingBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final cfg = _config(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cfg['bg'] as Color, borderRadius: BorderRadius.circular(20)),
      child: Text(cfg['label'] as String,
        style: TextStyle(
          fontSize: 11, fontWeight: FontWeight.w600,
          color: cfg['text'] as Color, fontFamily: 'Inter')),
    );
  }

  Map<String, dynamic> _config(String s) {
    switch (s) {
      case 'paid':
        return {'label': 'Lunas',              'bg': const Color(0xFFF0FDF4), 'text': const Color(0xFF16A34A)};
      case 'pending':
        return {'label': 'Menunggu Verifikasi','bg': const Color(0xFFFFFBEB), 'text': const Color(0xFFD97706)};
      case 'overdue':
        return {'label': 'Jatuh Tempo',        'bg': const Color(0xFFFEF2F2), 'text': const Color(0xFFDC2626)};
      case 'rejected':
        return {'label': 'Ditolak',            'bg': const Color(0xFFFEE2E2), 'text': const Color(0xFFB91C1C)};
      case 'unpaid':
        return {'label': 'Belum Bayar',        'bg': const Color(0xFFFEF2F2), 'text': const Color(0xFFEF4444)};
      default:
        return {'label': s, 'bg': const Color(0xFFF1F5F9), 'text': AppColors.textSecondary};
    }
  }
}

class _CheckoutBadge extends StatelessWidget {
  final String status;
  const _CheckoutBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final cfg = _config(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cfg['bg'] as Color, borderRadius: BorderRadius.circular(20)),
      child: Text(cfg['label'] as String,
        style: TextStyle(
          fontSize: 11, fontWeight: FontWeight.w600,
          color: cfg['text'] as Color, fontFamily: 'Inter')),
    );
  }

  Map<String, dynamic> _config(String s) {
    switch (s) {
      case 'checkout_requested':
        return {'label': 'Menunggu',  'bg': const Color(0xFFFFFBEB), 'text': const Color(0xFFD97706)};
      case 'completed':
        return {'label': 'Selesai',   'bg': const Color(0xFFF0FDF4), 'text': const Color(0xFF16A34A)};
      case 'checkout_rejected':
        return {'label': 'Ditolak',   'bg': const Color(0xFFFEF2F2), 'text': const Color(0xFFEF4444)};
      case 'expired':
        return {'label': 'Kadaluarsa','bg': const Color(0xFFF1F5F9), 'text': AppColors.textSecondary};
      default:
        return {'label': s, 'bg': const Color(0xFFF1F5F9), 'text': AppColors.textSecondary};
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// INFO ITEM — reusable detail row dengan icon
// ─────────────────────────────────────────────────────────────────────────────
class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _InfoItem({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 14, color: AppColors.textTertiary),
      const SizedBox(width: 6),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
          style: const TextStyle(
            fontSize: 10, color: AppColors.textTertiary, fontFamily: 'Inter')),
        const SizedBox(height: 2),
        Text(value,
          style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w700,
            color: valueColor ?? AppColors.textPrimary, fontFamily: 'Inter')),
      ])),
    ]);
  }
}