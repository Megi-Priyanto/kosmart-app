import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/user_service.dart';
import '../../../core/utils/format_helper.dart';
import '../../../shared/widgets/app_widgets.dart';
import 'room_detail_screen.dart';

// ══════════════════════════════════════════════════════════════
//  RoomsScreen
//  Mirrors: resources/views/user/rooms/index.blade.php
// ══════════════════════════════════════════════════════════════
class RoomsScreen extends StatefulWidget {
  /// Bisa dipanggil dari Navigator.pushNamed('/rooms', arguments: {...})
  /// atau langsung lewat constructor
  const RoomsScreen({super.key, this.tempatKosId});

  final int? tempatKosId;

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  // ── State ──────────────────────────────────────────────────
  List<Map<String, dynamic>> _rooms = [];
  Map<String, dynamic>? _tempatKos;
  Map<String, dynamic>? _stats;
  Map<String, dynamic>? _ulasan;
  List<String> _types = [];
  List<String> _floors = [];

  bool _isLoading = true;
  String? _errorMsg;
  int _page = 1;
  bool _hasMore = true;

  // Filter
  String? _selectedType;
  String? _selectedFloor;
  int? _maxPrice;

  final _scrollCtrl = ScrollController();

  // Opsi harga max
  static const _priceOptions = [
    {'label': 'Tanpa Batas', 'value': null},
    {'label': 'Rp 1.000.000', 'value': 1000000},
    {'label': 'Rp 1.500.000', 'value': 1500000},
    {'label': 'Rp 2.000.000', 'value': 2000000},
  ];

  // ── Lifecycle ──────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _loadRooms();
    _scrollCtrl.addListener(() {
      if (_scrollCtrl.position.pixels >
          _scrollCtrl.position.maxScrollExtent - 200) {
        if (_hasMore && !_isLoading) _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────
  int? get _resolvedKosId {
    if (widget.tempatKosId != null) return widget.tempatKosId;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final v = args?['tempat_kos_id'];
    if (v == null) return null;
    return v is int ? v : int.tryParse('$v');
  }

  // ── Data loading ───────────────────────────────────────────
  Future<void> _loadRooms({bool reset = false}) async {
    if (reset) {
      setState(() {
        _rooms = [];
        _page = 1;
        _hasMore = true;
      });
    }
    setState(() => _isLoading = true);

    final result = await UserService.getRooms(
      tempatKosId: _resolvedKosId,
      type: _selectedType,
      floor: _selectedFloor,
      maxPrice: _maxPrice,
      page: _page,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        final data = result['data'];
        final newRooms = List<Map<String, dynamic>>.from(data['data'] ?? []);
        if (reset || _page == 1) {
          _rooms = newRooms;
        } else {
          _rooms.addAll(newRooms);
        }
        final meta = data['meta'] as Map<String, dynamic>?;
        _hasMore = (meta?['current_page'] ?? 1) < (meta?['last_page'] ?? 1);
        _stats = data['stats'] as Map<String, dynamic>?;
        _ulasan = data['ulasan'] as Map<String, dynamic>?;
        _tempatKos = data['tempat_kos'] as Map<String, dynamic>?;
        _types = List<String>.from(data['types'] ?? []);
        _floors = List<String>.from(data['floors'] ?? []);
      } else {
        _errorMsg = result['message'];
      }
    });
  }

  Future<void> _loadMore() async {
    _page++;
    await _loadRooms();
  }

  // ── Build ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _loadRooms(reset: true),
          color: AppColors.primary,
          child: _isLoading && _rooms.isEmpty
              ? const LoadingWidget(message: 'Memuat daftar kamar...')
              : _errorMsg != null
                  ? _buildError()
                  : CustomScrollView(
                      controller: _scrollCtrl,
                      slivers: [
                        _buildAppBar(),
                        SliverToBoxAdapter(child: _buildKosHeader()),
                        SliverToBoxAdapter(child: _buildFilterSection()),
                        if (_rooms.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Daftar Kamar',
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary, fontFamily: 'Inter')),
                                  Text('${_rooms.length} kamar',
                                      style: const TextStyle(fontSize: 13,
                                          color: AppColors.textSecondary, fontFamily: 'Inter')),
                                ],
                              ),
                            ),
                          ),
                        if (_rooms.isEmpty && !_isLoading)
                          SliverToBoxAdapter(child: _buildEmpty())
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.58,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (_, i) => _buildRoomCard(_rooms[i]),
                                childCount: _rooms.length,
                              ),
                            ),
                          ),
                        if (_hasMore)
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(
                                  child: CircularProgressIndicator(color: AppColors.primary)),
                            ),
                          ),
                        if (_ulasan != null && (_ulasan!['total_ulasan'] ?? 0) > 0)
                          SliverToBoxAdapter(child: _buildUlasanSection()),
                        const SliverToBoxAdapter(child: SizedBox(height: 24)),
                      ],
                    ),
        ),
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────
  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: AppColors.surface,
      floating: true,
      snap: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Text('Daftar Kos',
              style: TextStyle(fontSize: 13, color: AppColors.primary, fontFamily: 'Inter')),
        ),
        const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.textTertiary),
        Expanded(
          child: Text(
            _tempatKos?['nama_kos'] ?? 'Semua Kamar',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary, fontFamily: 'Inter'),
          ),
        ),
      ]),
      actions: [
        IconButton(
          icon: const Icon(Icons.tune_rounded, color: AppColors.textPrimary),
          onPressed: _showFilterSheet,
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.border),
      ),
    );
  }

  // ── Header Kos (gradient) ──────────────────────────────────
  Widget _buildKosHeader() {
    final kos = _tempatKos;
    final stats = _stats;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: AppColors.primary.withOpacity(0.3),
          blurRadius: 20, offset: const Offset(0, 8),
        )],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(kos?['nama_kos'] ?? 'Daftar Kamar Kos',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                      color: Colors.white, fontFamily: 'Inter')),
              const SizedBox(height: 6),
              if (kos?['alamat'] != null)
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.location_on_outlined, color: Colors.white70, size: 16),
                  const SizedBox(width: 4),
                  Expanded(child: Text(kos!['alamat'],
                      style: const TextStyle(fontSize: 12, color: Colors.white70, fontFamily: 'Inter'))),
                ]),
              const SizedBox(height: 6),
              if (kos?['telepon'] != null)
                Row(children: [
                  const Icon(Icons.phone_outlined, color: Colors.white70, size: 14),
                  const SizedBox(width: 4),
                  Text(kos!['telepon'],
                      style: const TextStyle(fontSize: 12, color: Colors.white70, fontFamily: 'Inter')),
                ]),
            ])),
            if (kos?['logo'] != null) ...[
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72, height: 72,
                  child: Image.network(kos!['logo'], fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _logoPlaceholder(),
                    loadingBuilder: (_, child, p) => p == null ? child : _logoPlaceholder()),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 16),
          if (stats != null)
            Row(children: [
              _buildStatItem('${stats['total'] ?? 0}', 'Total Kamar'),
              _buildStatItem('${stats['available'] ?? 0}', 'Tersedia'),
              _buildStatItem('${stats['occupied'] ?? 0}', 'Terisi'),
              _buildStatItem('${stats['maintenance'] ?? 0}', 'Maintenance'),
            ]),
        ]),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) => Expanded(
    child: Column(children: [
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900,
          color: Colors.white, fontFamily: 'Inter')),
      Text(label, textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.8), fontFamily: 'Inter')),
    ]),
  );

  Widget _logoPlaceholder() => Container(
    color: Colors.white.withOpacity(0.2),
    child: const Icon(Icons.home_rounded, color: Colors.white54, size: 32),
  );

  // ── Filter Section ─────────────────────────────────────────
  Widget _buildFilterSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: _FilterDropdown<String?>(
            label: 'Tipe Kamar',
            value: _selectedType,
            items: [null, ..._types],
            itemLabel: (v) => v == null ? 'Semua Tipe' : _capitalize(v),
            onChanged: (v) { setState(() => _selectedType = v); _loadRooms(reset: true); },
          )),
          const SizedBox(width: 10),
          Expanded(child: _FilterDropdown<String?>(
            label: 'Lantai',
            value: _selectedFloor,
            items: [null, ..._floors],
            itemLabel: (v) => v == null ? 'Semua Lantai' : v,
            onChanged: (v) { setState(() => _selectedFloor = v); _loadRooms(reset: true); },
          )),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _FilterDropdown<int?>(
            label: 'Harga Max',
            value: _maxPrice,
            items: _priceOptions.map((e) => e['value'] as int?).toList(),
            itemLabel: (v) => v == null ? 'Tanpa Batas' : 'Rp ${_fmtNum(v)}',
            onChanged: (v) { setState(() => _maxPrice = v); _loadRooms(reset: true); },
          )),
          const SizedBox(width: 10),
          Expanded(child: GestureDetector(
            onTap: () => _loadRooms(reset: true),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFEA580C)]),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: const Center(child: Text('Cari',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700,
                      fontSize: 14, fontFamily: 'Inter'))),
            ),
          )),
        ]),
      ]),
    );
  }

  // ── Room Card ──────────────────────────────────────────────
  // onTap → RoomDetailScreen (BUKAN langsung ke Booking)
  Widget _buildRoomCard(Map<String, dynamic> room) {
    final status = room['status'] ?? '';
    final isAvailable = status == 'available';
    final isOccupied = status == 'occupied';
    final isMaintenance = status == 'maintenance';

    final images = List<String>.from(room['images'] ?? []);
    final String fotoUrl = FormatHelper.imageUrl(
        images.isNotEmpty ? images.first : room['foto'] as String?);

    final facilities = List<String>.from(room['facilities'] ?? room['fasilitas'] ?? []);

    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => RoomDetailScreen(room: room))),
      child: Opacity(
        opacity: isMaintenance ? 0.6 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            boxShadow: AppColors.cardShadow,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Foto
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: SizedBox(
                height: 120, width: double.infinity,
                child: Stack(fit: StackFit.expand, children: [
                  fotoUrl.isNotEmpty
                      ? Image.network(fotoUrl, fit: BoxFit.cover,
                          loadingBuilder: (_, child, p) => p == null ? child : _roomImgPlaceholder(),
                          errorBuilder: (_, __, ___) => _roomImgPlaceholder())
                      : _roomImgPlaceholder(),
                  // Badge Tipe
                  if (room['type'] != null)
                    Positioned(top: 8, left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.white,
                            borderRadius: BorderRadius.circular(20)),
                        child: Text(_capitalize(room['type']),
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary, fontFamily: 'Inter')),
                      )),
                  // Badge Status
                  Positioned(top: 8, right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isAvailable ? AppColors.success
                            : isOccupied ? Colors.blue : Colors.orange,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isAvailable ? 'Tersedia' : isOccupied ? 'Terisi' : 'Maintenance',
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700,
                            color: Colors.white, fontFamily: 'Inter')),
                    )),
                ]),
              ),
            ),
            // Konten
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Kamar ${room['room_number'] ?? ''}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary, fontFamily: 'Inter')),
                  const SizedBox(height: 3),
                  Text(
                    [
                      if (room['floor'] != null) room['floor'],
                      if (room['size'] != null || room['luas'] != null)
                        '${room['size'] ?? room['luas']} m²',
                    ].join(' • '),
                    style: const TextStyle(fontSize: 10,
                        color: AppColors.textSecondary, fontFamily: 'Inter')),
                  const SizedBox(height: 6),
                  if (facilities.isNotEmpty)
                    Wrap(
                      spacing: 4, runSpacing: 4,
                      children: facilities.take(3).map((f) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(6)),
                        child: Text(f, style: const TextStyle(fontSize: 9,
                            color: AppColors.primary, fontWeight: FontWeight.w600,
                            fontFamily: 'Inter')),
                      )).toList(),
                    ),
                  const Spacer(),
                  Text(FormatHelper.formatCurrency(room['price'] ?? 0),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800,
                        color: AppColors.primary, fontFamily: 'Inter')),
                  Text('/${room['jenis_sewa'] ?? 'bulan'}',
                    style: const TextStyle(fontSize: 10,
                        color: AppColors.textSecondary, fontFamily: 'Inter')),
                  const SizedBox(height: 8),
                  _buildRoomActionButton(room, isAvailable, isOccupied),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  // Tombol di card — semua status menuju RoomDetailScreen
  Widget _buildRoomActionButton(Map<String, dynamic> room, bool isAvailable, bool isOccupied) {
    if (isAvailable) {
      return GestureDetector(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => RoomDetailScreen(room: room))),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFEA580C)]),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(child: Text('Lihat Detail',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                  color: Colors.white, fontFamily: 'Inter'))),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: isOccupied ? const Color(0xFFE5E7EB) : Colors.orange.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(child: Text(
        isOccupied ? 'Sudah Terisi' : 'Sedang Maintenance',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
            color: isOccupied ? AppColors.textSecondary : Colors.orange.shade700,
            fontFamily: 'Inter'))),
    );
  }

  Widget _roomImgPlaceholder() => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
    ),
  );

  // ── Ulasan Section ─────────────────────────────────────────
  Widget _buildUlasanSection() {
    final ulasan = _ulasan!;
    final avgRating = (ulasan['avg_rating'] as num?)?.toDouble() ?? 0.0;
    final totalUlasan = ulasan['total_ulasan'] ?? 0;
    final distribution = ulasan['rating_distribution'] as Map<String, dynamic>?;
    final ulasanList = List<Map<String, dynamic>>.from(ulasan['list'] ?? []);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Divider(color: AppColors.border),
        const SizedBox(height: 16),
        Row(children: [
          Container(width: 36, height: 36,
            decoration: BoxDecoration(color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.star_rounded, color: AppColors.primary, size: 20)),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Rating & Ulasan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary, fontFamily: 'Inter')),
            Text('$totalUlasan ulasan dari penghuni',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontFamily: 'Inter')),
          ]),
        ]),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Column(children: [
              Text(avgRating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900,
                    color: AppColors.primary, fontFamily: 'Inter', height: 1)),
              Row(children: List.generate(5, (i) => Icon(Icons.star_rounded,
                  size: 16,
                  color: (i + 1) <= avgRating.round()
                      ? AppColors.primary : const Color(0xFFE5E7EB)))),
              const SizedBox(height: 4),
              Text('dari $totalUlasan ulasan',
                style: const TextStyle(fontSize: 10,
                    color: AppColors.textSecondary, fontFamily: 'Inter')),
            ]),
            const SizedBox(width: 24),
            Expanded(child: Column(
              children: List.generate(5, (idx) {
                final star = 5 - idx;
                final d = distribution?['$star'] as Map<String, dynamic>?;
                final pct = (d?['percent'] as num?)?.toDouble() ?? 0.0;
                final count = d?['count'] ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(children: [
                    Text('$star', style: const TextStyle(fontSize: 11,
                        color: AppColors.textSecondary, fontFamily: 'Inter')),
                    const SizedBox(width: 4),
                    const Icon(Icons.star_rounded, size: 11, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Expanded(child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(value: pct / 100, minHeight: 8,
                          backgroundColor: const Color(0xFFF3F4F6),
                          valueColor: const AlwaysStoppedAnimation(AppColors.primary)),
                    )),
                    const SizedBox(width: 6),
                    SizedBox(width: 20,
                      child: Text('$count', textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 10,
                            color: AppColors.textSecondary, fontFamily: 'Inter'))),
                  ]),
                );
              }),
            )),
          ]),
        ),
        const SizedBox(height: 16),
        if (ulasanList.isNotEmpty)
          ...ulasanList.take(6).map((u) => _UlasanCard(ulasan: u)),
      ]),
    );
  }

  // ── Empty & Error ──────────────────────────────────────────
  Widget _buildEmpty() => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(children: [
        const Icon(Icons.meeting_room_outlined, size: 56, color: AppColors.textTertiary),
        const SizedBox(height: 12),
        const Text('Belum Ada Kamar',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
              color: AppColors.textSecondary, fontFamily: 'Inter')),
        const SizedBox(height: 6),
        const Text('Saat ini tidak ada kamar yang terdaftar di tempat kos ini.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppColors.textTertiary, fontFamily: 'Inter')),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(color: AppColors.primary,
                borderRadius: BorderRadius.circular(10)),
            child: const Text('Cari Tempat Kos Lain',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700,
                  fontSize: 13, fontFamily: 'Inter')),
          ),
        ),
      ]),
    ),
  );

  Widget _buildError() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AlertBanner(message: _errorMsg!),
        const SizedBox(height: 16),
        PrimaryButton(text: 'Coba Lagi',
            onPressed: () => _loadRooms(reset: true), fullWidth: false),
      ]),
    ),
  );

  // ── Filter Bottom Sheet ────────────────────────────────────
  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter Kamar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
            const SizedBox(height: 16),
            const Text('Tipe Kamar',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
            const SizedBox(height: 10),
            Wrap(spacing: 8,
              children: _types.map((t) => FilterChip(
                label: Text(_capitalize(t)),
                selected: _selectedType == t,
                onSelected: (v) {
                  Navigator.pop(context);
                  setState(() => _selectedType = v ? t : null);
                  _loadRooms(reset: true);
                },
              )).toList()),
            const SizedBox(height: 16),
          ]),
      ),
    );
  }

  // ── Utils ──────────────────────────────────────────────────
  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  String _fmtNum(int n) => n.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}

// ══════════════════════════════════════════════════════════════
//  Filter Dropdown Widget
// ══════════════════════════════════════════════════════════════
class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final void Function(T) onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
          color: AppColors.primary, fontFamily: 'Inter')),
      const SizedBox(height: 4),
      DropdownButtonFormField<T>(
        value: value,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFFDE68A))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFFDE68A))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary)),
        ),
        style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontFamily: 'Inter'),
        items: items.map((item) => DropdownMenuItem<T>(
          value: item,
          child: Text(itemLabel(item),
            style: const TextStyle(fontSize: 12, fontFamily: 'Inter')),
        )).toList(),
        onChanged: (v) {
          if (v != null || null is T) onChanged(v as T);
        },
      ),
    ]);
  }
}

// ══════════════════════════════════════════════════════════════
//  Ulasan Card Widget
// ══════════════════════════════════════════════════════════════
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
    final komentar = widget.ulasan['komentar'] as String? ?? 'Tidak ada komentar.';
    final userName = widget.ulasan['user']?['name'] as String? ?? 'Anonim';
    final createdAt = widget.ulasan['created_at'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          ...List.generate(5, (i) => Icon(Icons.star_rounded, size: 14,
              color: (i + 1) <= rating ? AppColors.primary : const Color(0xFFE5E7EB))),
          const SizedBox(width: 6),
          Text(rating.toStringAsFixed(1),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                color: AppColors.primary, fontFamily: 'Inter')),
        ]),
        const SizedBox(height: 8),
        Text('"$komentar"',
          maxLines: _expanded ? null : 3,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic,
              color: AppColors.textSecondary, height: 1.6, fontFamily: 'Inter')),
        if (!_expanded && komentar.length > 100)
          GestureDetector(
            onTap: () => setState(() => _expanded = true),
            child: const Text('...selengkapnya',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                  color: AppColors.primary, fontFamily: 'Inter'))),
        if (_expanded)
          GestureDetector(
            onTap: () => setState(() => _expanded = false),
            child: const Text('↑ Sembunyikan',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                  color: AppColors.primary, fontFamily: 'Inter'))),
        const SizedBox(height: 8),
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 8),
        Row(children: [
          CircleAvatar(radius: 13, backgroundColor: AppColors.primary,
            child: Text(userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                  color: Colors.white, fontFamily: 'Inter'))),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(userName, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary, fontFamily: 'Inter')),
            Text(_timeAgo(createdAt), style: const TextStyle(fontSize: 10,
                color: AppColors.textSecondary, fontFamily: 'Inter')),
          ]),
        ]),
      ]),
    );
  }

  String _timeAgo(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateStr);
      final diff = DateTime.now().difference(dt);
      if (diff.inDays >= 365) return '${(diff.inDays / 365).floor()} tahun lalu';
      if (diff.inDays >= 30) return '${(diff.inDays / 30).floor()} bulan lalu';
      if (diff.inDays > 0) return '${diff.inDays} hari lalu';
      if (diff.inHours > 0) return '${diff.inHours} jam lalu';
      if (diff.inMinutes > 0) return '${diff.inMinutes} menit lalu';
      return 'Baru saja';
    } catch (_) {
      return '';
    }
  }
}