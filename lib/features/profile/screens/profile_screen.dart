import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/user_service.dart';
import '../../../core/utils/format_helper.dart';
import '../../../shared/models/auth_provider.dart';
import '../../../shared/widgets/app_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final result = await UserService.getProfile();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success'] == true) _profile = result['data'];
    });
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700)),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?',
          style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary, fontFamily: 'Inter')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().logout();
              if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            child: const Text('Keluar', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _isLoading
            ? const LoadingWidget(message: 'Memuat profil...')
            : RefreshIndicator(
                onRefresh: _loadProfile,
                color: AppColors.primary,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const SizedBox(height: 10),
                    // Header profil
                    Center(child: Column(children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: AppColors.primary,
                        child: Text(auth.userInitials, style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w800,
                          color: Colors.white, fontFamily: 'Inter',
                        )),
                      ),
                      const SizedBox(height: 14),
                      Text(auth.userName, style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary, fontFamily: 'Inter',
                      )),
                      const SizedBox(height: 4),
                      Text(auth.userEmail, style: const TextStyle(
                        fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Inter',
                      )),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('User', style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700,
                          color: AppColors.primary, fontFamily: 'Inter',
                        )),
                      ),
                    ])),
                    const SizedBox(height: 28),

                    // Info profil
                    _buildSection('Informasi Akun', [
                      _buildInfoTile(Icons.person_outline, 'Nama Lengkap', _profile?['name'] ?? '-'),
                      _buildInfoTile(Icons.email_outlined, 'Email', _profile?['email'] ?? '-'),
                      _buildInfoTile(Icons.phone_outlined, 'No. Telepon', _profile?['phone'] ?? '-'),
                      _buildInfoTile(Icons.calendar_today_outlined, 'Bergabung',
                        FormatHelper.formatDate(_profile?['created_at'])),
                    ]),
                    const SizedBox(height: 16),

                    // Aksi profil
                    _buildSection('Pengaturan', [
                      _buildActionTile(Icons.edit_outlined, 'Edit Profil', AppColors.primary, () {
                        _showEditProfileSheet(context, auth);
                      }),
                      _buildActionTile(Icons.lock_outline, 'Ganti Password', AppColors.info, () {
                        _showChangePasswordSheet(context);
                      }),
                      _buildActionTile(Icons.email_outlined, 'Ganti Email', AppColors.warning, () {}),
                    ]),
                    const SizedBox(height: 16),

                    // Logout
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: ListTile(
                        onTap: _logout,
                        leading: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.errorSurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
                        ),
                        title: const Text('Keluar', style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700,
                          color: AppColors.error, fontFamily: 'Inter',
                        )),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(child: Text(
                      '© ${DateTime.now().year} KosSmart',
                      style: const TextStyle(fontSize: 12, color: AppColors.textTertiary, fontFamily: 'Inter'),
                    )),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(title, style: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700,
              color: AppColors.textTertiary, fontFamily: 'Inter',
            )),
          ),
          const Divider(height: 1, color: AppColors.border),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(
            fontSize: 11, color: AppColors.textTertiary, fontFamily: 'Inter')),
          Text(value, style: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.w600,
            color: AppColors.textPrimary, fontFamily: 'Inter')),
        ]),
      ]),
    );
  }

  Widget _buildActionTile(IconData icon, String label, Color color, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(label, style: const TextStyle(
        fontSize: 14, fontWeight: FontWeight.w600,
        color: AppColors.textPrimary, fontFamily: 'Inter',
      )),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
    );
  }

  void _showEditProfileSheet(BuildContext context, AuthProvider auth) {
    final nameCtrl = TextEditingController(text: auth.userName);
    final phoneCtrl = TextEditingController(text: _profile?['phone'] ?? '');
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (_, setS) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('Edit Profil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
              const Spacer(),
              IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
            ]),
            const SizedBox(height: 16),
            const Text('Nama Lengkap', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
            const SizedBox(height: 8),
            TextField(controller: nameCtrl,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline, size: 20))),
            const SizedBox(height: 14),
            const Text('Nomor Telepon', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
            const SizedBox(height: 8),
            TextField(controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.phone_outlined, size: 20))),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, height: 48,
              child: ElevatedButton(
                onPressed: isLoading ? null : () async {
                  setS(() => isLoading = true);
                  final r = await UserService.updateProfile(name: nameCtrl.text, phone: phoneCtrl.text);
                  setS(() => isLoading = false);
                  if (!context.mounted) return;
                  Navigator.pop(ctx);
                  if (r['success'] == true) {
                    auth.updateUser({'name': nameCtrl.text, 'phone': phoneCtrl.text});
                    await _loadProfile();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Profil berhasil diperbarui!', style: TextStyle(fontFamily: 'Inter')),
                      backgroundColor: AppColors.success,
                    ));
                  }
                },
                child: isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan Perubahan', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _showChangePasswordSheet(BuildContext context) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool isLoading = false;
    String? error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (_, setS) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('Ganti Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
              const Spacer(),
              IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
            ]),
            const SizedBox(height: 16),
            if (error != null) ...[AlertBanner(message: error!), const SizedBox(height: 12)],
            TextField(controller: currentCtrl, obscureText: true,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
              decoration: const InputDecoration(labelText: 'Password Saat Ini', prefixIcon: Icon(Icons.lock_outline, size: 20))),
            const SizedBox(height: 12),
            TextField(controller: newCtrl, obscureText: true,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
              decoration: const InputDecoration(labelText: 'Password Baru', prefixIcon: Icon(Icons.lock_reset_outlined, size: 20))),
            const SizedBox(height: 12),
            TextField(controller: confirmCtrl, obscureText: true,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
              decoration: const InputDecoration(labelText: 'Konfirmasi Password', prefixIcon: Icon(Icons.lock_outline, size: 20))),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, height: 48,
              child: ElevatedButton(
                onPressed: isLoading ? null : () async {
                  if (newCtrl.text != confirmCtrl.text) {
                    setS(() => error = 'Password tidak cocok');
                    return;
                  }
                  setS(() { isLoading = true; error = null; });
                  final r = await UserService.updatePassword(
                    currentPassword: currentCtrl.text,
                    password: newCtrl.text,
                    passwordConfirmation: confirmCtrl.text,
                  );
                  setS(() => isLoading = false);
                  if (!context.mounted) return;
                  if (r['success'] == true) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Password berhasil diubah!', style: TextStyle(fontFamily: 'Inter')),
                      backgroundColor: AppColors.success,
                    ));
                  } else {
                    setS(() => error = r['message']);
                  }
                },
                child: isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan Password', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}