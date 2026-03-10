import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/user_service.dart';
import '../../../core/utils/format_helper.dart';
import '../../../shared/models/auth_provider.dart';
import '../../../shared/widgets/app_widgets.dart';

// ══════════════════════════════════════════════════════════════
//  DashboardScreen
// ══════════════════════════════════════════════════════════════
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  String? _errorMsg;
  final _searchCtrl = TextEditingController();
  String _selectedKota = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });
    final result = await UserService.getDashboard(
      search: _searchCtrl.text.trim(),
      kota: _selectedKota,
    );
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _data = result['data'];
      } else {
        _errorMsg = result['message'];
      }
    });
  }

  // ── build ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              // App Bar — logo & app name dari API
              _AppBar(
                logoUrl: _data?['logo_url'] as String?,
                appName: _data?['app_name'] as String? ?? 'KosSmart',
              ),

              if (_isLoading)
                const SliverFillRemaining(
                    child: LoadingWidget(message: 'Memuat dashboard...'))
              else if (_errorMsg != null)
                SliverFillRemaining(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AlertBanner(message: _errorMsg!),
                          const SizedBox(height: 16),
                          PrimaryButton(
                            text: 'Coba Lagi',
                            onPressed: _load,
                            fullWidth: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (_data != null)
                SliverToBoxAdapter(
                  child: _data!['is_tenant'] == true
                      ? _TenantView(data: _data!)
                      : _EmptyView(
                          data: _data!,
                          searchCtrl: _searchCtrl,
                          selectedKota: _selectedKota,
                          kotaList: List<String>.from(
                              _data!['kota_list'] ?? []),
                          onSearch: (kota) {
                            _selectedKota = kota;
                            _load();
                          },
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  App Bar (floating)
//  logo_url & app_name datang dari API (superadmin setting)
// ══════════════════════════════════════════════════════════════
class _AppBar extends StatelessWidget {
  const _AppBar({this.logoUrl, this.appName = 'KosSmart'});

  /// URL logo dari AppSetting (app_logo) — null = tampilkan ikon default
  final String? logoUrl;

  /// Nama aplikasi dari AppSetting (app_name)
  final String appName;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return SliverAppBar(
      backgroundColor: AppColors.surface,
      floating: true,
      snap: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          // ── Logo: network image dari superadmin, fallback ke ikon ──
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 36,
              height: 36,
              child: logoUrl != null && logoUrl!.isNotEmpty
                  ? Image.network(
                      logoUrl!,
                      fit: BoxFit.cover,
                      // Selama loading tampilkan background primary
                      loadingBuilder: (_, child, progress) =>
                          progress == null ? child : _logoFallback(),
                      // Jika error (file tidak ada) tampilkan fallback
                      errorBuilder: (_, __, ___) => _logoFallback(),
                    )
                  : _logoFallback(),
            ),
          ),
          const SizedBox(width: 10),
          // ── Nama aplikasi dari superadmin ──────────────────────────
          Text(
            appName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              fontFamily: 'Inter',
            ),
          ),
        ]),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            child: Text(
              auth.userInitials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.border),
      ),
    );
  }

  /// Fallback logo jika URL kosong atau error
  Widget _logoFallback() => Container(
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.home_rounded, color: Colors.white, size: 20),
      );
}

// ══════════════════════════════════════════════════════════════
//  Dashboard TENANT (punya kamar aktif)
//  Mirrors: dashboard.blade.php (tenant view)
// ══════════════════════════════════════════════════════════════
class _TenantView extends StatelessWidget {
  const _TenantView({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final rent = data['active_rent'] as Map<String, dynamic>?;
    final room = rent?['room'] as Map<String, dynamic>?;
    final kos = room?['kos'] as Map<String, dynamic>?;
    final payments =
        List<Map<String, dynamic>>.from(data['payment_history'] ?? []);
    final billingPerluDiulas =
        data['billing_perlu_diulas'] as Map<String, dynamic>?;
    final isCheckoutRequested = rent?['status'] == 'checkout_requested';

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Notifikasi billing perlu diulas ─────────────────
          if (billingPerluDiulas != null)
            _ReviewBanner(
              kosName: kos?['nama_kos'] ?? 'kos ini',
              billing: billingPerluDiulas,
            ),

          // ── Notifikasi checkout pending ──────────────────────
          if (isCheckoutRequested)
            _CheckoutPendingBanner(),

          // ── Hero image ───────────────────────────────────────
          _HeroImage(
            title: 'Selamat Datang',
            subtitle: 'Semoga hari Anda menyenangkan di kos pilihan Anda',
            imageUrl: data['hero_image_url'] as String?,
          ),

          const SizedBox(height: 20),

          // ── Informasi Kamar ──────────────────────────────────
          _InfoKamarCard(
            rent: rent,
            room: room,
            kos: kos,
            onViewDetail: () =>
                Navigator.pushNamed(context, '/room-detail'),
          ),

          const SizedBox(height: 16),

          // ── Riwayat Pembayaran ───────────────────────────────
          _PaymentHistoryCard(
            payments: payments,
            onViewAll: () =>
                Navigator.pushNamed(context, '/billing'),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Dashboard EMPTY (belum punya kamar)
//  Mirrors: index.blade.php (pilih tempat kos)
// ══════════════════════════════════════════════════════════════
class _EmptyView extends StatefulWidget {
  const _EmptyView({
    required this.data,
    required this.searchCtrl,
    required this.selectedKota,
    required this.kotaList,
    required this.onSearch,
  });

  final Map<String, dynamic> data;
  final TextEditingController searchCtrl;
  final String selectedKota;
  final List<String> kotaList;
  final void Function(String kota) onSearch;

  @override
  State<_EmptyView> createState() => _EmptyViewState();
}

class _EmptyViewState extends State<_EmptyView> {
  late String _kota;

  @override
  void initState() {
    super.initState();
    _kota = widget.selectedKota;
  }

  @override
  Widget build(BuildContext context) {
    final tempatKos = widget.data['tempat_kos'];
    final kosList = tempatKos != null
        ? List<Map<String, dynamic>>.from(tempatKos['data'] ?? [])
        : <Map<String, dynamic>>[];
    final total = tempatKos?['total'] ?? kosList.length;
    final pendingRent =
        widget.data['pending_rent'] as Map<String, dynamic>?;
    final billingPerluDiulas =
        widget.data['billing_perlu_diulas'] as Map<String, dynamic>?;
    final ulasanTerbaru =
        List<Map<String, dynamic>>.from(widget.data['ulasan_terbaru'] ?? []);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Notif billing perlu diulas ───────────────────────
          if (billingPerluDiulas != null)
            _ReviewBannerSimple(billing: billingPerluDiulas),

          // ── Notif booking pending ────────────────────────────
          if (pendingRent != null)
            _PendingBookingBanner(pendingRent: pendingRent),

          // ── Hero Image ───────────────────────────────────────
          _HeroImage(
            title: 'Temukan Kos Impian Anda',
            subtitle: 'Pilih dari $total tempat kos terbaik yang tersedia',
            imageUrl: widget.data['hero_image_url'] as String?,
          ),

          const SizedBox(height: 20),

          // ── Filter & Search ──────────────────────────────────
          _FilterCard(
            searchCtrl: widget.searchCtrl,
            kota: _kota,
            kotaList: widget.kotaList,
            onKotaChanged: (v) => setState(() => _kota = v ?? ''),
            onSearch: () => widget.onSearch(_kota),
            onReset: () {
              widget.searchCtrl.clear();
              setState(() => _kota = '');
              widget.onSearch('');
            },
          ),

          const SizedBox(height: 20),

          // ── Daftar Tempat Kos ────────────────────────────────
          if (kosList.isNotEmpty) ...[
            Text(
              'Pilih Tempat Kos',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  fontFamily: 'Inter'),
            ),
            const SizedBox(height: 2),
            Text('$total tempat kos tersedia',
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontFamily: 'Inter')),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: kosList.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.62,
              ),
              itemBuilder: (ctx, i) => _KosCard(kos: kosList[i]),
            ),
          ] else
            _EmptyKos(hasFilter: widget.searchCtrl.text.isNotEmpty ||
                _kota.isNotEmpty),

          // ── Ulasan Terbaru ───────────────────────────────────
          if (ulasanTerbaru.isNotEmpty) ...[
            const SizedBox(height: 32),
            _UlasanSection(ulasanList: ulasanTerbaru),
          ],

          // ── Cara Booking ─────────────────────────────────────
          const SizedBox(height: 32),
          const _CaraBookingCard(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  KOMPONEN BERSAMA
// ══════════════════════════════════════════════════════════════

/// Hero image dengan overlay teks — mirip <div.relative.mb-8> di blade
/// [imageUrl] datang dari API: hero_image_empty() atau tenant_dashboard_image()
class _HeroImage extends StatelessWidget {
  const _HeroImage({
    required this.title,
    required this.subtitle,
    this.imageUrl, // null = tampilkan gradient fallback
  });

  final String title;
  final String subtitle;

  /// URL gambar dari superadmin (AppSetting)
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 180,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── Background: foto dari superadmin atau gradient fallback ──
            if (imageUrl != null && imageUrl!.isNotEmpty)
              Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                // Saat loading tampilkan gradient dulu
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : _gradientFallback(),
                // Jika gagal load tetap pakai gradient
                errorBuilder: (_, __, ___) => _gradientFallback(),
              )
            else
              _gradientFallback(),

            // ── Overlay gelap agar teks tetap terbaca ───────────────────
            Container(color: Colors.black.withOpacity(0.45)),

            // ── Teks judul & subjudul ────────────────────────────────────
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8),
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Gradient fallback — tampil saat imageUrl null atau gagal load
  Widget _gradientFallback() => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1f2937), Color(0xFF374151)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      );
}

/// Banner notif billing perlu diulas (tenant view — gradient)
class _ReviewBanner extends StatelessWidget {
  const _ReviewBanner({required this.kosName, required this.billing});
  final String kosName;
  final Map<String, dynamic> billing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.star_rounded, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pembayaran Dikonfirmasi! 🎉',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Bagikan pengalaman di $kosName',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: () =>
              Navigator.pushNamed(context, '/ulasan/create', arguments: billing),
          style: TextButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primary,
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('⭐ Tulis',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  fontFamily: 'Inter')),
        ),
      ]),
    );
  }
}

/// Banner notif billing perlu diulas (empty view — subtle)
class _ReviewBannerSimple extends StatelessWidget {
  const _ReviewBannerSimple({required this.billing});
  final Map<String, dynamic> billing;

  @override
  Widget build(BuildContext context) {
    final kosName = billing['kos_name'] ?? 'kos';
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.primary.withOpacity(0.35), width: 1),
      ),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.star_rounded,
              color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bagikan Pengalaman Menginap Anda!',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      fontFamily: 'Inter')),
              Text(
                'Pembayaran untuk $kosName sudah dikonfirmasi.',
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontFamily: 'Inter'),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, '/ulasan/create',
              arguments: billing),
          style: TextButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Tulis',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  fontFamily: 'Inter')),
        ),
      ]),
    );
  }
}

/// Banner booking pending
class _PendingBookingBanner extends StatelessWidget {
  const _PendingBookingBanner({required this.pendingRent});
  final Map<String, dynamic> pendingRent;

  @override
  Widget build(BuildContext context) {
    final roomNumber =
        pendingRent['room']?['room_number'] ?? '-';
    final hasPendingCancel = pendingRent['has_pending_cancel'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        border: const Border(
            left: BorderSide(color: AppColors.primary, width: 4)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        const Icon(Icons.access_time_rounded,
            color: AppColors.primary, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Booking Anda Sedang Diproses',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      fontFamily: 'Inter')),
              Text(
                'Kamar $roomNumber — ditinjau admin maks. 1×24 jam.',
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontFamily: 'Inter'),
              ),
            ],
          ),
        ),
        if (!hasPendingCancel)
          TextButton(
            onPressed: () => _showCancelModal(context, pendingRent),
            style: TextButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Batalkan',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    fontFamily: 'Inter')),
          )
        else
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('Pembatalan Diproses',
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.orange,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter')),
          ),
      ]),
    );
  }

  void _showCancelModal(
      BuildContext context, Map<String, dynamic> pendingRent) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CancelBookingSheet(pendingRent: pendingRent),
    );
  }
}

/// Sheet modal batalkan booking
class _CancelBookingSheet extends StatelessWidget {
  const _CancelBookingSheet({required this.pendingRent});
  final Map<String, dynamic> pendingRent;

  static const _banks = [
    'BCA', 'BNI', 'BRI', 'Mandiri', 'CIMB Niaga', 'Bank Lainnya'
  ];

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(children: [
          const SizedBox(height: 12),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Batalkan Booking',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      fontFamily: 'Inter')),
            ),
          ),
          const Divider(height: 24),
          Expanded(
            child: ListView(
              controller: ctrl,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                // Form fields — dalam implementasi nyata gunakan TextEditingController
                _SheetField(label: 'Nama Bank', child: _bankDropdown()),
                const SizedBox(height: 14),
                _SheetField(
                    label: 'Nomor Rekening',
                    child: _textField('1234567890')),
                const SizedBox(height: 14),
                _SheetField(
                    label: 'Nama Pemilik Rekening',
                    child: _textField('JOHN DOE')),
                const SizedBox(height: 14),
                _SheetField(
                    label: 'Alasan Pembatalan (Opsional)',
                    child: _textArea()),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color:
                            AppColors.primary.withOpacity(0.3)),
                  ),
                  child: Text(
                    'Catatan: Admin akan memproses pengembalian dana DP sebesar '
                    'Rp ${_fmtCurrency(pendingRent['deposit_paid'])}.',
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontFamily: 'Inter'),
                  ),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12)),
                      ),
                      child: const Text('Batal',
                          style: TextStyle(fontFamily: 'Inter')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12)),
                      ),
                      child: const Text('Ajukan Pembatalan',
                          style: TextStyle(
                              fontFamily: 'Inter',
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _bankDropdown() {
    String? selected;
    return StatefulBuilder(builder: (ctx, set) {
      return DropdownButtonFormField<String>(
        value: selected,
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: AppColors.border)),
        ),
        hint: const Text('Pilih Bank',
            style: TextStyle(
                fontSize: 13,
                color: AppColors.textTertiary,
                fontFamily: 'Inter')),
        items: _banks
            .map((b) => DropdownMenuItem(
                value: b,
                child: Text(b,
                    style: const TextStyle(
                        fontSize: 13, fontFamily: 'Inter'))))
            .toList(),
        onChanged: (v) => set(() => selected = v),
      );
    });
  }

  Widget _textField(String hint) => TextFormField(
        style: const TextStyle(fontSize: 13, fontFamily: 'Inter'),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              color: AppColors.textTertiary, fontFamily: 'Inter'),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: AppColors.border)),
        ),
      );

  Widget _textArea() => TextFormField(
        maxLines: 3,
        style: const TextStyle(fontSize: 13, fontFamily: 'Inter'),
        decoration: InputDecoration(
          hintText: 'Jelaskan alasan Anda...',
          hintStyle: const TextStyle(
              color: AppColors.textTertiary, fontFamily: 'Inter'),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: AppColors.border)),
        ),
      );

  String _fmtCurrency(dynamic val) {
    if (val == null) return '0';
    final n = (val is num) ? val.toInt() : int.tryParse('$val') ?? 0;
    return n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              fontFamily: 'Inter')),
      const SizedBox(height: 6),
      child,
    ]);
  }
}

/// Banner notif checkout pending
class _CheckoutPendingBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        border: const Border(
            left: BorderSide(color: AppColors.primary, width: 4)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        const Icon(Icons.access_time_rounded,
            color: AppColors.primary, size: 22),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Permintaan checkout Anda sedang diproses admin.',
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppColors.textPrimary,
                fontFamily: 'Inter'),
          ),
        ),
      ]),
    );
  }
}

// ── Info Kamar Card (tenant) ───────────────────────────────────
class _InfoKamarCard extends StatelessWidget {
  const _InfoKamarCard({
    required this.rent,
    required this.room,
    required this.kos,
    required this.onViewDetail,
  });
  final Map<String, dynamic>? rent;
  final Map<String, dynamic>? room;
  final Map<String, dynamic>? kos;
  final VoidCallback onViewDetail;

  @override
  Widget build(BuildContext context) {
    final facilities =
        List<String>.from(room?['facilities'] ?? []);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            const Icon(Icons.home_rounded,
                color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            const Text('Informasi Kamar',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    fontFamily: 'Inter')),
          ]),
        ),
        const Divider(height: 1, color: AppColors.border),
        // Body
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            _KVRow('Nomor Kamar', room?['room_number'] ?? '-'),
            _KVRow('Lokasi', room?['floor'] ?? '-'),
            _KVRow('Ukuran',
                room?['size'] != null ? '${room!['size']} m²' : '-'),
            _KVRow('Status', null, statusActive: true),
            _KVRow('Tanggal Masuk',
                FormatHelper.formatDate(rent?['start_date'] ?? '')),
            if (facilities.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(color: AppColors.border),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Fasilitas:',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontFamily: 'Inter')),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: facilities
                    .map((f) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(f,
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                  fontFamily: 'Inter')),
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 16),
            const Divider(color: AppColors.border),
            const SizedBox(height: 12),
            _GradientButton(
              text: 'Lihat Detail Kamar',
              icon: Icons.visibility_rounded,
              onTap: onViewDetail,
            ),
          ]),
        ),
      ]),
    );
  }
}

// ── Payment History Card (tenant) ─────────────────────────────
class _PaymentHistoryCard extends StatelessWidget {
  const _PaymentHistoryCard(
      {required this.payments, required this.onViewAll});
  final List<Map<String, dynamic>> payments;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Riwayat Pembayaran',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      fontFamily: 'Inter')),
              GestureDetector(
                onTap: onViewAll,
                child: const Text('Lihat Semua →',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        fontFamily: 'Inter')),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.border),
        Padding(
          padding: const EdgeInsets.all(16),
          child: payments.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: EmptyState(
                      title: 'Belum ada riwayat pembayaran',
                      icon: Icons.receipt_long_outlined),
                )
              : Column(
                  children: payments
                      .map((p) => _PaymentRow(payment: p))
                      .toList()),
        ),
      ]),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});
  final Map<String, dynamic> payment;

  @override
  Widget build(BuildContext context) {
    final status = payment['status'] ?? '';
    final isConfirmed = status == 'confirmed' || status == 'paid';
    final isRejected = status == 'rejected';
    final color = isConfirmed
        ? AppColors.success
        : isRejected
            ? AppColors.error
            : AppColors.primary;

    final billing = payment['billing'] as Map<String, dynamic>?;
    final label = billing != null
        ? 'Tagihan ${_monthName(billing['billing_month'])} ${billing['billing_year']}'
        : 'Pembayaran';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isConfirmed
                ? Icons.check_circle_outline_rounded
                : Icons.pending_outlined,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'Inter')),
            Text(payment['payment_method'] ?? '',
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontFamily: 'Inter')),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(
            FormatHelper.formatCurrency(payment['amount'] ?? 0),
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontFamily: 'Inter'),
          ),
          StatusBadge(status: status),
        ]),
      ]),
    );
  }

  String _monthName(dynamic m) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    final i = (m is int) ? m : int.tryParse('$m') ?? 0;
    if (i < 1 || i > 12) return '';
    return months[i - 1];
  }
}

// ── Filter card (empty view) ──────────────────────────────────
class _FilterCard extends StatelessWidget {
  const _FilterCard({
    required this.searchCtrl,
    required this.kota,
    required this.kotaList,
    required this.onKotaChanged,
    required this.onSearch,
    required this.onReset,
  });
  final TextEditingController searchCtrl;
  final String kota;
  final List<String> kotaList;
  final void Function(String?) onKotaChanged;
  final VoidCallback onSearch;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(children: [
        // Search input
        TextField(
          controller: searchCtrl,
          style: const TextStyle(
              fontSize: 14,
              fontFamily: 'Inter',
              color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Cari nama kos, kota, alamat...',
            hintStyle: const TextStyle(
                color: AppColors.textTertiary, fontFamily: 'Inter'),
            prefixIcon: const Icon(Icons.search_rounded,
                color: AppColors.textTertiary, size: 20),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppColors.primary)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          onSubmitted: (_) => onSearch(),
        ),
        const SizedBox(height: 10),
        // Kota dropdown
        DropdownButtonFormField<String>(
          value: kota.isEmpty ? null : kota,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppColors.border)),
          ),
          hint: const Text('Semua Kota',
              style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                  fontFamily: 'Inter')),
          items: [
            const DropdownMenuItem<String>(
                value: '',
                child: Text('Semua Kota',
                    style:
                        TextStyle(fontSize: 13, fontFamily: 'Inter'))),
            ...kotaList.map((k) => DropdownMenuItem(
                value: k,
                child: Text(k,
                    style: const TextStyle(
                        fontSize: 13, fontFamily: 'Inter')))),
          ],
          onChanged: onKotaChanged,
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: _GradientButton(
              text: 'Cari',
              icon: Icons.search_rounded,
              onTap: onSearch,
            ),
          ),
          if (searchCtrl.text.isNotEmpty || kota.isNotEmpty) ...[
            const SizedBox(width: 10),
            OutlinedButton(
              onPressed: onReset,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Reset',
                  style: TextStyle(
                      fontSize: 13, fontFamily: 'Inter')),
            ),
          ],
        ]),
      ]),
    );
  }
}

// ── Kos Card (grid 2 kolom) ───────────────────────────────────
class _KosCard extends StatelessWidget {
  const _KosCard({required this.kos});
  final Map<String, dynamic> kos;

  @override
  Widget build(BuildContext context) {
    // Field foto di TempatKos hanya 'logo' (lihat model TempatKos.php)
    final String? logoUrl = kos['logo'] as String?;
    final avgRating = kos['avg_rating'];
    final kamarTersedia = kos['kamar_tersedia'] ?? 0;
    final totalKamar = kos['total_kamar'] ?? 0;
    final tersedia = kamarTersedia > 0;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/rooms',
          arguments: {'tempat_kos_id': kos['id']}),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Gambar ───────────────────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14)),
              child: SizedBox(
                height: 110,
                width: double.infinity,
                child: Stack(fit: StackFit.expand, children: [
                  // Tampilkan logo kos dari superadmin, fallback ke gradient
                  logoUrl != null && logoUrl.isNotEmpty
                      ? Image.network(
                          logoUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (_, child, progress) =>
                              progress == null ? child : _kosPlaceholder(),
                          errorBuilder: (_, __, ___) => _kosPlaceholder(),
                        )
                      : _kosPlaceholder(),
                  // Badge Aktif
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 4),
                        const Text('Aktif',
                            style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFamily: 'Inter')),
                      ]),
                    ),
                  ),
                  // Badge rating
                  if (avgRating != null)
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(children: [
                          const Icon(Icons.star_rounded,
                              size: 11, color: Color(0xFFF59E0B)),
                          const SizedBox(width: 3),
                          Text(
                            double.tryParse('$avgRating')
                                    ?.toStringAsFixed(1) ??
                                '$avgRating',
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFamily: 'Inter'),
                          ),
                        ]),
                      ),
                    ),
                ]),
              ),
            ),
            // ── Content ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kos['nama_kos'] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        fontFamily: 'Inter'),
                  ),
                  if (avgRating != null) ...[
                    const SizedBox(height: 3),
                    Row(children: [
                      ...List.generate(
                          5,
                          (i) => Icon(
                                Icons.star_rounded,
                                size: 11,
                                color: (i + 1) <=
                                        ((double.tryParse('$avgRating') ??
                                                    0)
                                                .round())
                                    ? const Color(0xFFF59E0B)
                                    : const Color(0xFFE5E7EB),
                              )),
                      const SizedBox(width: 3),
                      Text(
                        '${double.tryParse('$avgRating')?.toStringAsFixed(1) ?? avgRating}'
                        ' (${kos['total_ulasan'] ?? 0})',
                        style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                            fontFamily: 'Inter'),
                      ),
                    ]),
                  ],
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        size: 12,
                        color: AppColors.textTertiary),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        [
                          if (kos['kecamatan'] != null)
                            'Kec. ${kos['kecamatan']}',
                          kos['kota'] ?? '',
                          kos['provinsi'] ?? '',
                        ]
                            .where((s) => s.isNotEmpty)
                            .join(', '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                            fontFamily: 'Inter'),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        const Icon(Icons.home_rounded,
                            size: 13,
                            color: AppColors.primary),
                        const SizedBox(width: 3),
                        Text('$totalKamar Kamar',
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                                fontFamily: 'Inter')),
                      ]),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: tersedia
                              ? AppColors.success.withOpacity(0.1)
                              : Colors.red.withOpacity(0.08),
                          borderRadius:
                              BorderRadius.circular(8),
                        ),
                        child: Text(
                          tersedia
                              ? '$kamarTersedia Tersedia'
                              : 'Penuh',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: tersedia
                                  ? AppColors.success
                                  : Colors.red.shade600,
                              fontFamily: 'Inter'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _GradientButton(
                    text: 'Lihat Kamar',
                    trailingIcon: Icons.arrow_forward_ios_rounded,
                    onTap: () => Navigator.pushNamed(context,
                        '/rooms',
                        arguments: {'tempat_kos_id': kos['id']}),
                    compact: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kosPlaceholder() => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Icon(Icons.home_rounded,
              size: 36, color: Colors.white54),
        ),
      );
}

// ── Ulasan Terbaru ────────────────────────────────────────────
class _UlasanSection extends StatelessWidget {
  const _UlasanSection({required this.ulasanList});
  final List<Map<String, dynamic>> ulasanList;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.star_rounded,
                color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Ulasan Terbaru',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    fontFamily: 'Inter')),
            const Text('Pengalaman nyata dari penghuni kos',
                style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontFamily: 'Inter')),
          ]),
        ]),
        const SizedBox(height: 16),
        ...ulasanList.map((u) => _UlasanCard(ulasan: u)),
      ],
    );
  }
}

class _UlasanCard extends StatefulWidget {
  const _UlasanCard({required this.ulasan});
  final Map<String, dynamic> ulasan;

  @override
  State<_UlasanCard> createState() => _UlasanCardState();
}

class _UlasanCardState extends State<_UlasanCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final rating = (widget.ulasan['rating'] as num?)?.toInt() ?? 0;
    final komentar =
        widget.ulasan['komentar'] as String? ?? 'Tidak ada komentar.';
    final userName =
        widget.ulasan['user']?['name'] as String? ?? 'Anonim';
    final kosName = widget.ulasan['tempat_kos']?['nama_kos'] ?? '-';
    final createdAt = widget.ulasan['created_at'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nama kos badge
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(kosName,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontFamily: 'Inter')),
          ),
          const SizedBox(height: 10),
          // Bintang
          Row(children: [
            ...List.generate(
              5,
              (i) => Icon(
                Icons.star_rounded,
                size: 14,
                color: (i + 1) <= rating
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFFE5E7EB),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              rating.toStringAsFixed(1),
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontFamily: 'Inter'),
            ),
          ]),
          const SizedBox(height: 8),
          // Komentar (collapsible)
          Text(
            '"$komentar"',
            maxLines: _expanded ? null : 3,
            overflow: _expanded
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
                height: 1.6,
                fontFamily: 'Inter'),
          ),
          if (!_expanded && komentar.length > 120)
            GestureDetector(
              onTap: () => setState(() => _expanded = true),
              child: const Text('...selengkapnya',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      fontFamily: 'Inter')),
            ),
          if (_expanded)
            GestureDetector(
              onTap: () => setState(() => _expanded = false),
              child: const Text('↑ Sembunyikan',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      fontFamily: 'Inter')),
            ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          // User info
          Row(children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.primary,
              child: Text(
                userName.isNotEmpty
                    ? userName[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFamily: 'Inter'),
              ),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(userName,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      fontFamily: 'Inter')),
              Text(
                _timeAgo(createdAt),
                style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                    fontFamily: 'Inter'),
              ),
            ]),
          ]),
        ],
      ),
    );
  }

  String _timeAgo(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateStr);
      final diff = DateTime.now().difference(dt);
      if (diff.inDays >= 365)
        return '${(diff.inDays / 365).floor()} tahun lalu';
      if (diff.inDays >= 30)
        return '${(diff.inDays / 30).floor()} bulan lalu';
      if (diff.inDays > 0) return '${diff.inDays} hari lalu';
      if (diff.inHours > 0) return '${diff.inHours} jam lalu';
      if (diff.inMinutes > 0) return '${diff.inMinutes} menit lalu';
      return 'Baru saja';
    } catch (_) {
      return '';
    }
  }
}

// ── Cara Booking Card ─────────────────────────────────────────
class _CaraBookingCard extends StatelessWidget {
  const _CaraBookingCard();

  static const _steps = [
    'Pilih tempat kos yang Anda inginkan',
    'Lihat daftar kamar yang tersedia',
    'Isi form booking dengan lengkap',
    'Upload bukti transfer DP (50% dari harga sewa)',
    'Tunggu konfirmasi dari admin (maksimal 1×24 jam)',
    'Setelah disetujui, Anda dapat langsung menempati kamar',
    'Berikan ulasan setelah pembayaran dikonfirmasi',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Cara Booking Kamar',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        fontFamily: 'Inter')),
                const SizedBox(height: 8),
                ..._steps.asMap().entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${e.key + 1}. ',
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                  fontFamily: 'Inter'),
                            ),
                            Expanded(
                              child: Text(
                                e.value,
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    fontFamily: 'Inter'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty kos state ───────────────────────────────────────────
class _EmptyKos extends StatelessWidget {
  const _EmptyKos({required this.hasFilter});
  final bool hasFilter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(children: [
        const Icon(Icons.home_work_outlined,
            size: 56, color: AppColors.textTertiary),
        const SizedBox(height: 12),
        const Text('Tidak Ada Tempat Kos',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                fontFamily: 'Inter')),
        const SizedBox(height: 4),
        Text(
          hasFilter
              ? 'Tidak ditemukan hasil untuk pencarian Anda.'
              : 'Belum ada tempat kos yang tersedia saat ini.',
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 13,
              color: AppColors.textTertiary,
              fontFamily: 'Inter'),
        ),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  SHARED UTILITY WIDGETS
// ══════════════════════════════════════════════════════════════

/// Baris key–value untuk info kamar
class _KVRow extends StatelessWidget {
  const _KVRow(this.label, this.value, {this.statusActive = false});
  final String label;
  final String? value;
  final bool statusActive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontFamily: 'Inter')),
          statusActive
              ? Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Aktif',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                          fontFamily: 'Inter')),
                )
              : Text(
                  value ?? '-',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      fontFamily: 'Inter'),
                ),
        ],
      ),
    );
  }
}

/// Tombol gradient kuning–oranye (mirip btn di blade)
class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.text,
    required this.onTap,
    this.icon,
    this.trailingIcon,
    this.compact = false,
  });
  final String text;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
            horizontal: 16, vertical: compact ? 8 : 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: compact ? 14 : 18),
              const SizedBox(width: 6),
            ],
            Text(
              text,
              style: TextStyle(
                  fontSize: compact ? 12 : 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: 'Inter'),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 4),
              Icon(trailingIcon, color: Colors.white, size: 13),
            ],
          ],
        ),
      ),
    );
  }
}