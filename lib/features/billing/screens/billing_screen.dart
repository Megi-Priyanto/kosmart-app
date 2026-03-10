import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/user_service.dart';
import '../../../core/utils/format_helper.dart';
import '../../../shared/widgets/app_widgets.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  List<Map<String, dynamic>> _billings = [];
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  String? _errorMsg;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _loadBillings();
  }

  Future<void> _loadBillings() async {
    setState(() { _isLoading = true; _errorMsg = null; });
    final result = await UserService.getBillings(status: _selectedStatus);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _billings = List<Map<String, dynamic>>.from(result['data']['data'] ?? []);
        _stats = result['data']['stats'];
      } else {
        _errorMsg = result['message'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const KosSmartAppBar(title: 'Tagihan', showBack: false),
      body: RefreshIndicator(
        onRefresh: _loadBillings,
        color: AppColors.primary,
        child: _isLoading
            ? const LoadingWidget(message: 'Memuat tagihan...')
            : _errorMsg != null
                ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    AlertBanner(message: _errorMsg!),
                    const SizedBox(height: 16),
                    PrimaryButton(text: 'Coba Lagi', onPressed: _loadBillings, fullWidth: false),
                  ]))
                : CustomScrollView(slivers: [
                    // Stats
                    if (_stats != null)
                      SliverToBoxAdapter(child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(children: [
                          Row(children: [
                            _buildStatCard('Total', '${_stats!['total']}', AppColors.info, Icons.receipt_long_outlined),
                            const SizedBox(width: 10),
                            _buildStatCard('Belum Bayar', '${_stats!['unpaid']}', AppColors.error, Icons.pending_outlined),
                          ]),
                          const SizedBox(height: 10),
                          Row(children: [
                            _buildStatCard('Lunas', '${_stats!['paid']}', AppColors.success, Icons.check_circle_outline),
                            const SizedBox(width: 10),
                            _buildStatCard('Jatuh Tempo', '${_stats!['overdue']}', AppColors.warning, Icons.warning_amber_outlined),
                          ]),
                        ]),
                      )),

                    // Filter
                    SliverToBoxAdapter(child: _buildFilter()),

                    // List
                    if (_billings.isEmpty)
                      const SliverFillRemaining(child: EmptyState(
                        title: 'Belum ada tagihan',
                        subtitle: 'Tagihan akan muncul setelah booking dikonfirmasi',
                        icon: Icons.receipt_long_outlined,
                      ))
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        sliver: SliverList(delegate: SliverChildBuilderDelegate(
                          (_, i) => _buildBillingCard(_billings[i]),
                          childCount: _billings.length,
                        )),
                      ),
                  ]),
      ),
    );
  }

  Widget _buildBillingCard(Map<String, dynamic> billing) {
    final isOverdue = billing['is_overdue'] == true;
    final status = isOverdue ? 'overdue' : (billing['status'] ?? '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOverdue ? AppColors.errorBorder : AppColors.border,
          width: isOverdue ? 1.5 : 1,
        ),
        boxShadow: AppColors.cardShadow,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, '/billing-detail', arguments: billing['id']),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getBillingTypeColor(billing['tipe']).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_getBillingTypeIcon(billing['tipe']),
                  color: _getBillingTypeColor(billing['tipe']), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_getBillingTypeLabel(billing['tipe']), style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary, fontFamily: 'Inter',
                )),
                Text(
                  FormatHelper.formatMonth(billing['billing_month'] ?? 1, billing['billing_year'] ?? 0),
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontFamily: 'Inter'),
                ),
              ])),
              StatusBadge(status: status),
            ]),
            const SizedBox(height: 12),
            Container(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Total Tagihan', style: TextStyle(
                  fontSize: 11, color: AppColors.textSecondary, fontFamily: 'Inter')),
                Text(FormatHelper.formatCurrency(billing['total_amount'] ?? 0),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary, fontFamily: 'Inter')),
              ]),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Text('Jatuh Tempo', style: TextStyle(
                  fontSize: 11, color: AppColors.textSecondary, fontFamily: 'Inter')),
                Text(FormatHelper.formatDate(billing['due_date']),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Inter',
                    color: isOverdue ? AppColors.error : AppColors.textPrimary)),
              ]),
            ]),
            if (status != 'paid' && status != 'cancelled') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/payment', arguments: billing['id']),
                  icon: const Icon(Icons.payment_rounded, size: 16),
                  label: const Text('Bayar Sekarang', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _buildFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(children: [
        _buildFilterChip('Semua', null),
        const SizedBox(width: 8),
        _buildFilterChip('Belum Bayar', 'unpaid'),
        const SizedBox(width: 8),
        _buildFilterChip('Lunas', 'paid'),
        const SizedBox(width: 8),
        _buildFilterChip('Jatuh Tempo', 'overdue'),
      ]),
    );
  }

  Widget _buildFilterChip(String label, String? value) {
    final isSelected = _selectedStatus == value;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedStatus = value);
        _loadBillings();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Text(label, style: TextStyle(
          fontSize: 12, fontFamily: 'Inter', fontWeight: FontWeight.w600,
          color: isSelected ? Colors.white : AppColors.textSecondary,
        )),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
            color: color, fontFamily: 'Inter')),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontFamily: 'Inter')),
        ]),
      ]),
    ));
  }

  Color _getBillingTypeColor(String? type) {
    switch (type) {
      case 'dp': return AppColors.info;
      case 'bulanan': return AppColors.primary;
      case 'pelunasan': return AppColors.success;
      default: return AppColors.textSecondary;
    }
  }

  IconData _getBillingTypeIcon(String? type) {
    switch (type) {
      case 'dp': return Icons.home_outlined;
      case 'bulanan': return Icons.calendar_month_outlined;
      case 'pelunasan': return Icons.done_all_rounded;
      default: return Icons.receipt_outlined;
    }
  }

  String _getBillingTypeLabel(String? type) {
    switch (type) {
      case 'dp': return 'Uang Muka (DP)';
      case 'bulanan': return 'Tagihan Bulanan';
      case 'pelunasan': return 'Pelunasan';
      default: return type ?? '-';
    }
  }
}