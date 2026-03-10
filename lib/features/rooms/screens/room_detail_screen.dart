import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/user_service.dart';
import '../../../core/utils/format_helper.dart';
import '../../booking/screens/booking_create_screen.dart';

// ══════════════════════════════════════════════════════════════
//  RoomDetailScreen
//  Mirrors: resources/views/user/rooms/show.blade.php
// ══════════════════════════════════════════════════════════════
class RoomDetailScreen extends StatefulWidget {
  final Map<String, dynamic> room;
  const RoomDetailScreen({super.key, required this.room});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  int _currentImageIndex = 0;
  final PageController _pageCtrl = PageController();

  // ── State dari API ────────────────────────────────────────
  bool _isLoading = true;
  Map<String, dynamic>? _roomDetail;
  Map<String, dynamic> _kosInfo = {};
  List<Map<String, dynamic>> _relatedRooms = [];

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  // ── Fetch full detail dari API ────────────────────────────
  Future<void> _loadDetail() async {
    final roomId = widget.room['id'];
    if (roomId == null) {
      setState(() {
        _roomDetail = widget.room;
        _isLoading = false;
      });
      return;
    }

    final result = await UserService.getRoom(
        roomId is int ? roomId : int.tryParse('$roomId') ?? 0);

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        _roomDetail = Map<String, dynamic>.from(data['room'] as Map? ?? {});

        // RoomSelectionController.show() mengembalikan key 'kos_info'
        // Berisi: nama_kos, alamat, kota, provinsi, telepon, email,
        //         whatsapp, checkin_time, checkout_time,
        //         general_facilities, rules, stats
        final rawKos = data['kos_info'] ?? data['tempat_kos'];
        _kosInfo = rawKos != null
            ? Map<String, dynamic>.from(rawKos as Map)
            : {};

        final rawRelated = data['related_rooms'] as List? ?? [];
        _relatedRooms = rawRelated
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      } else {
        // fallback ke data dari list jika API gagal
        _roomDetail = widget.room;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final room = _roomDetail ?? widget.room;
    final status = room['status'] as String? ?? '';
    final isAvailable = status == 'available';
    final images = List<String>.from(room['images'] ?? []);
    final facilities = List<String>.from(
        room['facilities'] ?? room['fasilitas'] ?? []);
    final price =
        double.tryParse(room['price']?.toString() ?? '0') ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF59E0B)))
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 280,
                  pinned: true,
                  backgroundColor: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  leading: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 18),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: _buildImageGallery(images, room, isAvailable),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(1),
                    child: Container(height: 1, color: const Color(0xFFE2E8F0)),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRoomInfoCard(room, price),
                      const SizedBox(height: 12),
                      if (facilities.isNotEmpty) ...[
                        _buildFacilitiesCard(facilities),
                        const SizedBox(height: 12),
                      ],
                      if (_kosInfo.isNotEmpty) ...[
                        _buildKosInfoCard(_kosInfo),
                        const SizedBox(height: 12),
                        _buildKontakCard(_kosInfo),
                        const SizedBox(height: 12),
                      ],
                      if (_relatedRooms.isNotEmpty) ...[
                        _buildRelatedRooms(_relatedRooms),
                        const SizedBox(height: 12),
                      ],
                      _buildTipsCard(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: _isLoading
          ? null
          : _buildBottomBar(room, price, isAvailable, _kosInfo),
    );
  }

  // ── IMAGE GALLERY ─────────────────────────────────────────
  Widget _buildImageGallery(
      List<String> images, Map<String, dynamic> room, bool isAvailable) {
    if (images.isEmpty) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
        ),
        child: const Center(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_not_supported_outlined, size: 56, color: Colors.white54),
            SizedBox(height: 8),
            Text('Foto belum tersedia',
                style: TextStyle(color: Colors.white70, fontFamily: 'Inter')),
          ],
        )),
      );
    }

    return Stack(fit: StackFit.expand, children: [
      PageView.builder(
        controller: _pageCtrl,
        itemCount: images.length,
        onPageChanged: (i) => setState(() => _currentImageIndex = i),
        itemBuilder: (_, i) => Image.network(
          FormatHelper.imageUrl(images[i]),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFFF59E0B),
            child: const Icon(Icons.meeting_room_rounded, color: Colors.white, size: 48),
          ),
        ),
      ),
      if (images.length > 1) ...[
        Positioned(
          left: 12, top: 0, bottom: 0,
          child: Center(child: _navButton(Icons.chevron_left_rounded, () {
            if (_currentImageIndex > 0) {
              _pageCtrl.previousPage(
                  duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
            }
          })),
        ),
        Positioned(
          right: 12, top: 0, bottom: 0,
          child: Center(child: _navButton(Icons.chevron_right_rounded, () {
            if (_currentImageIndex < images.length - 1) {
              _pageCtrl.nextPage(
                  duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
            }
          })),
        ),
      ],
      Positioned(
        bottom: 16, right: 16,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text('${_currentImageIndex + 1} / ${images.length}',
              style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'Inter')),
        ),
      ),
      Positioned(
        bottom: 16, left: 16,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isAvailable ? const Color(0xFF16A34A) : Colors.orange,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(isAvailable ? '✓ Tersedia' : 'Tidak Tersedia',
            style: const TextStyle(color: Colors.white, fontSize: 12,
                fontWeight: FontWeight.w700, fontFamily: 'Inter')),
        ),
      ),
      if (images.length > 1)
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            color: Colors.black.withOpacity(0.3),
            child: SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _pageCtrl.animateToPage(i,
                      duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
                  child: Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _currentImageIndex == i ? Colors.white : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(FormatHelper.imageUrl(images[i]),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: Colors.grey)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ]);
  }

  Widget _navButton(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    ),
  );

  // ── ROOM INFO CARD ────────────────────────────────────────
  Widget _buildRoomInfoCard(Map<String, dynamic> room, double price) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Kamar ${room['room_number'] ?? ''}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B), fontFamily: 'Inter')),
            const SizedBox(height: 4),
            Text('${room['floor'] ?? ''} • ${room['size'] ?? room['luas'] ?? ''} m²',
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontFamily: 'Inter')),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(FormatHelper.formatCurrency(price),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                    color: Color(0xFFF59E0B), fontFamily: 'Inter')),
            Text('per ${room['jenis_sewa'] ?? 'bulan'}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
          ]),
        ]),
        const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: Color(0xFFE2E8F0), height: 1)),
        Row(children: [
          _quickInfo(Icons.person_outline_rounded, const Color(0xFFFEF3C7),
              const Color(0xFFF59E0B), 'Kapasitas', '${room['capacity'] ?? 1} Orang'),
          _quickInfo(Icons.grid_view_rounded, const Color(0xFFDBEAFE),
              const Color(0xFF2563EB), 'Tipe', _capitalize(room['type']?.toString() ?? '')),
          _quickInfo(Icons.calendar_today_outlined, const Color(0xFFE0E7FF),
              const Color(0xFF4F46E5), 'Jenis Sewa',
              _capitalize(room['jenis_sewa']?.toString() ?? 'bulan')),
          _quickInfo(Icons.window_outlined, const Color(0xFFDCFCE7),
              const Color(0xFF16A34A), 'Jendela',
              (room['has_window'] == true || room['has_window'] == 1) ? 'Ada' : 'Tidak'),
        ]),
        if ((room['description'] ?? room['deskripsi'])?.toString().isNotEmpty == true) ...[
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(color: Color(0xFFE2E8F0), height: 1)),
          const Text('Deskripsi',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B), fontFamily: 'Inter')),
          const SizedBox(height: 8),
          Text((room['description'] ?? room['deskripsi']).toString(),
              style: const TextStyle(fontSize: 13, color: Color(0xFF475569),
                  fontFamily: 'Inter', height: 1.6)),
        ],
      ]),
    );
  }

  Widget _quickInfo(IconData icon, Color bgColor, Color iconColor, String label, String value) {
    return Expanded(child: Column(children: [
      Container(
        width: 44, height: 44,
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      const SizedBox(height: 6),
      Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontFamily: 'Inter')),
      const SizedBox(height: 2),
      Text(value, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B), fontFamily: 'Inter')),
    ]));
  }

  // ── FASILITAS KAMAR ───────────────────────────────────────
  Widget _buildFacilitiesCard(List<String> facilities) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Fasilitas Kamar',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 4.5,
          children: facilities.map((f) => Row(children: [
            const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text(f, style: const TextStyle(
                fontSize: 13, color: Color(0xFF475569), fontFamily: 'Inter'))),
          ])).toList(),
        ),
      ]),
    );
  }

  // ── TENTANG KOS (amber gradient) ─────────────────────────
  // Menampilkan: nama, alamat, telepon, whatsapp,
  //              fasilitas umum, peraturan kos
  Widget _buildKosInfoCard(Map<String, dynamic> kosInfo) {
    final generalFacilities = _parseList(kosInfo['general_facilities']);
    final rules             = _parseList(kosInfo['rules']);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF59E0B), Color(0xFFB45309)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: const Color(0xFFF59E0B).withOpacity(0.3),
            blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // Header
        const Row(children: [
          Icon(Icons.apartment_rounded, color: Colors.white, size: 20),
          SizedBox(width: 8),
          Text('Tentang Kos', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
              color: Colors.white, fontFamily: 'Inter')),
        ]),
        const SizedBox(height: 14),

        // Nama kos
        Text(kosInfo['nama_kos']?.toString() ?? '',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                color: Colors.white, fontFamily: 'Inter')),
        const SizedBox(height: 4),
        // Alamat lengkap
        Text(_buildAlamatText(kosInfo),
            style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.85),
                fontFamily: 'Inter')),
        const SizedBox(height: 14),

        // Telepon & WA
        Row(children: [
          Expanded(child: _kosInfoItem('Telepon',
              kosInfo['telepon']?.toString() ?? '-')),
          if ((kosInfo['whatsapp'] ?? '').toString().isNotEmpty)
            Expanded(child: _kosInfoItem('WhatsApp',
                kosInfo['whatsapp'].toString())),
        ]),

        // ── Fasilitas Umum ────────────────────────────────
        if (generalFacilities.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(height: 1, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 12),
          Text('Fasilitas Umum:', style: TextStyle(fontSize: 12,
              fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.9),
              fontFamily: 'Inter')),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6,
              children: generalFacilities.map((f) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: Text(f, style: const TextStyle(fontSize: 11,
                    color: Color(0xFFF59E0B), fontWeight: FontWeight.w600,
                    fontFamily: 'Inter')),
              )).toList()),
        ],

        // ── Peraturan Kos ─────────────────────────────────
        if (rules.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(height: 1, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 12),
          Text('Peraturan Kos:', style: TextStyle(fontSize: 12,
              fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.9),
              fontFamily: 'Inter')),
          const SizedBox(height: 8),
          ...rules.take(10).map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.info_outline_rounded, color: Colors.white70, size: 14),
              const SizedBox(width: 6),
              Expanded(child: Text(r, style: TextStyle(fontSize: 12,
                  color: Colors.white.withOpacity(0.85), fontFamily: 'Inter', height: 1.4))),
            ]),
          )),
        ],
      ]),
    );
  }

  Widget _kosInfoItem(String label, String value) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 11,
            color: Colors.white.withOpacity(0.75), fontFamily: 'Inter')),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
            color: Colors.white, fontFamily: 'Inter')),
      ]);

  // ── HUBUNGI KAMI ──────────────────────────────────────────
  Widget _buildKontakCard(Map<String, dynamic> kosInfo) {
    final checkinTime  = kosInfo['checkin_time']?.toString();
    final checkoutTime = kosInfo['checkout_time']?.toString();
    final telepon  = kosInfo['telepon']?.toString() ?? '';
    final whatsapp = kosInfo['whatsapp']?.toString() ?? '';
    final email    = kosInfo['email']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: const Color(0xFFF59E0B).withOpacity(0.25),
            blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Hubungi Kami', style: TextStyle(fontSize: 16,
            fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Inter')),
        const SizedBox(height: 16),

        // Alamat
        _kontakRow(icon: Icons.location_on_outlined,
            label: 'Alamat', value: _buildAlamatText(kosInfo)),

        // Telepon
        if (telepon.isNotEmpty) ...[
          const SizedBox(height: 12),
          _kontakRow(icon: Icons.phone_outlined, label: 'Telepon', value: telepon,
              onTap: () => _copyToClipboard(telepon, 'Nomor telepon')),
        ],

        // WhatsApp
        if (whatsapp.isNotEmpty) ...[
          const SizedBox(height: 12),
          _kontakRow(icon: Icons.chat_outlined, label: 'WhatsApp', value: whatsapp,
              onTap: () => _copyToClipboard(
                  whatsapp.replaceAll(RegExp(r'[^0-9]'), ''), 'Nomor WA')),
        ],

        // Email
        if (email.isNotEmpty) ...[
          const SizedBox(height: 12),
          _kontakRow(icon: Icons.email_outlined, label: 'Email', value: email,
              onTap: () => _copyToClipboard(email, 'Email')),
        ],

        // Check-in / Check-out
        if (checkinTime != null || checkoutTime != null) ...[
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.white.withOpacity(0.25)),
          const SizedBox(height: 14),
          Row(children: [
            if (checkinTime != null)
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Check-in', style: TextStyle(fontSize: 11,
                    color: Colors.white.withOpacity(0.75), fontFamily: 'Inter')),
                const SizedBox(height: 4),
                Text('${_formatJam(checkinTime)} WIB',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800,
                        color: Colors.white, fontFamily: 'Inter')),
              ])),
            if (checkoutTime != null)
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Check-out', style: TextStyle(fontSize: 11,
                    color: Colors.white.withOpacity(0.75), fontFamily: 'Inter')),
                const SizedBox(height: 4),
                Text('${_formatJam(checkoutTime)} WIB',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800,
                        color: Colors.white, fontFamily: 'Inter')),
              ])),
          ]),
        ],
      ]),
    );
  }

  Widget _kontakRow({
    required IconData icon, required String label, required String value,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 11,
              color: Colors.white.withOpacity(0.75), fontFamily: 'Inter')),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
              color: Colors.white, fontFamily: 'Inter', height: 1.4)),
          if (onTap != null) ...[
            const SizedBox(height: 2),
            Text('Ketuk untuk menyalin', style: TextStyle(fontSize: 10,
                color: Colors.white.withOpacity(0.6), fontFamily: 'Inter')),
          ],
        ])),
      ]),
    );
  }

  // ── RELATED ROOMS ─────────────────────────────────────────
  Widget _buildRelatedRooms(List<Map<String, dynamic>> related) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Kamar Lain yang Tersedia',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B), fontFamily: 'Inter')),
        const SizedBox(height: 14),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: related.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final r = related[i];
              final imgs = List<String>.from(r['images'] ?? []);
              final rPrice = double.tryParse(r['price']?.toString() ?? '0') ?? 0;
              final fotoUrl = imgs.isNotEmpty ? FormatHelper.imageUrl(imgs.first) : '';
              return GestureDetector(
                onTap: () => Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => RoomDetailScreen(room: r))),
                child: Container(
                  width: 130,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: fotoUrl.isNotEmpty
                          ? Image.network(fotoUrl, height: 80, width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                  height: 80, color: const Color(0xFFF59E0B)))
                          : Container(height: 80, decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                  colors: [Color(0xFFF59E0B), Color(0xFFEA580C)]))),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Kamar ${r['room_number'] ?? ''}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                                color: Color(0xFF1E293B), fontFamily: 'Inter')),
                        Text(r['floor']?.toString() ?? '',
                            style: const TextStyle(fontSize: 10,
                                color: Color(0xFF94A3B8), fontFamily: 'Inter')),
                        const SizedBox(height: 4),
                        Text(FormatHelper.formatCurrency(rPrice),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800,
                                color: Color(0xFFF59E0B), fontFamily: 'Inter')),
                      ]),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  // ── TIPS ──────────────────────────────────────────────────
  Widget _buildTipsCard() {
    final tips = [
      'Pastikan Anda sudah melihat kondisi kamar secara langsung atau via video call',
      'Tanyakan detail pembayaran dan deposit yang diperlukan',
      'Baca peraturan kos dengan teliti sebelum booking',
      'Simpan bukti pembayaran dan perjanjian sewa',
    ];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFF59E0B), size: 18),
          SizedBox(width: 8),
          Text('Tips Booking', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
              color: Color(0xFF92400E), fontFamily: 'Inter')),
        ]),
        const SizedBox(height: 12),
        ...tips.asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${e.key + 1}.', style: const TextStyle(fontSize: 12,
                color: Color(0xFF92400E), fontWeight: FontWeight.w700, fontFamily: 'Inter')),
            const SizedBox(width: 8),
            Expanded(child: Text(e.value, style: const TextStyle(fontSize: 12,
                color: Color(0xFF92400E), fontFamily: 'Inter', height: 1.5))),
          ]),
        )),
      ]),
    );
  }

  // ── BOTTOM BAR ────────────────────────────────────────────
  Widget _buildBottomBar(Map<String, dynamic> room, double price,
      bool isAvailable, Map<String, dynamic> kosInfo) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
            blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Harga Sewa', style: TextStyle(fontSize: 11,
                  color: Color(0xFF94A3B8), fontFamily: 'Inter')),
              Text(FormatHelper.formatCurrency(price),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                      color: Color(0xFFF59E0B), fontFamily: 'Inter')),
              Text('per ${room['jenis_sewa'] ?? 'bulan'}',
                  style: const TextStyle(fontSize: 10,
                      color: Color(0xFF94A3B8), fontFamily: 'Inter')),
            ]),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _CheckItem('Kamar tersedia untuk booking'),
              _CheckItem('Bisa langsung pindah'),
              _CheckItem('Sistem pembayaran fleksibel'),
            ]),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: isAvailable
                    ? () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => BookingCreateScreen(room: room)))
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isAvailable
                      ? AppColors.primary : const Color(0xFFCBD5E1),
                  disabledBackgroundColor: const Color(0xFFCBD5E1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: Text(isAvailable ? 'Booking Sekarang' : 'Tidak Tersedia',
                    style: const TextStyle(fontSize: 15,
                        fontWeight: FontWeight.w700, fontFamily: 'Inter')),
              ),
            ),
            if (isAvailable && (kosInfo['whatsapp'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(width: 10),
              Container(
                decoration: BoxDecoration(color: const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(12)),
                child: IconButton(
                  onPressed: () => _copyToClipboard(
                      kosInfo['whatsapp'].toString().replaceAll(RegExp(r'[^0-9]'), ''),
                      'Nomor WA'),
                  icon: const Icon(Icons.chat_outlined, color: Colors.white, size: 22),
                  tooltip: 'Hubungi via WhatsApp',
                ),
              ),
            ],
            const SizedBox(width: 10),
            Container(
              decoration: BoxDecoration(color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12)),
              child: IconButton(
                onPressed: () => _copyToClipboard(
                    'KosSmart - Kamar ${room['room_number']}', 'Link'),
                icon: const Icon(Icons.share_outlined,
                    color: Color(0xFF64748B), size: 22),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────
  String _buildAlamatText(Map<String, dynamic> kosInfo) {
    final parts = [
      kosInfo['alamat']?.toString(),
      kosInfo['kota']?.toString(),
      kosInfo['provinsi']?.toString(),
    ].where((e) => e != null && e.isNotEmpty).toList();
    return parts.join(', ');
  }

  String _formatJam(String s) => s.length >= 5 ? s.substring(0, 5) : s;

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('✓ $label berhasil disalin!'),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xFF16A34A)));
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  List<String> _parseList(dynamic v) {
    if (v == null) return [];
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String) {
      if (v.startsWith('[')) {
        try {
          return v.replaceAll('[', '').replaceAll(']', '').replaceAll('"', '')
              .split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        } catch (_) {}
      }
      return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    return [];
  }
}

class _CheckItem extends StatelessWidget {
  final String text;
  const _CheckItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.check_circle_outline_rounded, size: 12, color: Color(0xFF16A34A)),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 10,
            color: Color(0xFF64748B), fontFamily: 'Inter')),
      ]),
    );
  }
}