import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/auth_provider.dart';
import '../../../shared/widgets/app_widgets.dart';
import 'otp_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _agreed = false;
  String? _errorMsg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String _getPasswordStrength(String pass) {
    if (pass.length < 6) return 'weak';
    if (pass.length < 10) return 'medium';
    if (RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])').hasMatch(pass)) return 'strong';
    return 'medium';
  }

  Color _strengthColor(String s) => s == 'strong'
      ? AppColors.success : s == 'medium'
      ? AppColors.primary : AppColors.error;

  double _strengthWidth(String s) => s == 'strong' ? 1.0 : s == 'medium' ? 0.66 : 0.33;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      setState(() => _errorMsg = 'Anda harus menyetujui syarat dan ketentuan');
      return;
    }

    setState(() => _errorMsg = null);
    final auth = context.read<AuthProvider>();
    final result = await auth.register(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      password: _passCtrl.text,
      passwordConfirmation: _confirmCtrl.text,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => OtpScreen(email: _emailCtrl.text.trim()),
      ));
    } else {
      setState(() => _errorMsg = result['message']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strength = _getPasswordStrength(_passCtrl.text);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // Header
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.textPrimary),
                    padding: EdgeInsets.zero,
                  ),
                  const Expanded(child: SizedBox()),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.cardShadow,
                ),
                child: const Icon(Icons.home_rounded, size: 38, color: AppColors.primary),
              ),
              const SizedBox(height: 14),
              const Text('Buat Akun Baru', style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.w800,
                color: AppColors.textPrimary, fontFamily: 'Inter',
              )),
              const SizedBox(height: 6),
              const Text('Daftarkan diri Anda di KosSmart', style: TextStyle(
                fontSize: 13, color: AppColors.textSecondary, fontFamily: 'Inter',
              )),
              const SizedBox(height: 28),

              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorMsg != null) ...[
                        AlertBanner(message: _errorMsg!),
                        const SizedBox(height: 16),
                      ],

                      // Nama
                      _buildLabel('Nama Lengkap'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameCtrl,
                        style: const TextStyle(fontSize: 14, fontFamily: 'Inter', color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          hintText: 'Masukkan nama lengkap',
                          prefixIcon: Icon(Icons.person_outline, size: 20),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Nama wajib diisi';
                          if (v.length < 3) return 'Nama minimal 3 karakter';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Email
                      _buildLabel('Alamat Email'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(fontSize: 14, fontFamily: 'Inter', color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          hintText: 'nama@email.com',
                          prefixIcon: Icon(Icons.email_outlined, size: 20),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Email wajib diisi';
                          if (!v.contains('@')) return 'Format email tidak valid';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // No HP
                      _buildLabel('Nomor Telepon'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(fontSize: 14, fontFamily: 'Inter', color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          hintText: '0812xxxx (opsional)',
                          prefixIcon: Icon(Icons.phone_outlined, size: 20),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Password
                      _buildLabel('Password'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscurePass,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 14, fontFamily: 'Inter', color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Min 8 karakter',
                          prefixIcon: const Icon(Icons.lock_outline, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              size: 20, color: AppColors.textTertiary),
                            onPressed: () => setState(() => _obscurePass = !_obscurePass),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Password wajib diisi';
                          if (v.length < 8) return 'Password minimal 8 karakter';
                          return null;
                        },
                      ),
                      // Strength bar
                      if (_passCtrl.text.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: _strengthWidth(strength),
                              backgroundColor: AppColors.surfaceVariant,
                              valueColor: AlwaysStoppedAnimation(_strengthColor(strength)),
                              minHeight: 4,
                            ),
                          )),
                          const SizedBox(width: 8),
                          Text(strength == 'strong' ? 'Kuat' : strength == 'medium' ? 'Sedang' : 'Lemah',
                            style: TextStyle(fontSize: 11, color: _strengthColor(strength),
                              fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                        ]),
                      ],
                      const SizedBox(height: 16),

                      // Konfirmasi password
                      _buildLabel('Konfirmasi Password'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _confirmCtrl,
                        obscureText: _obscureConfirm,
                        style: const TextStyle(fontSize: 14, fontFamily: 'Inter', color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Ulangi password',
                          prefixIcon: const Icon(Icons.lock_outline, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              size: 20, color: AppColors.textTertiary),
                            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Konfirmasi password wajib diisi';
                          if (v != _passCtrl.text) return 'Password tidak cocok';
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Terms
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Transform.scale(
                            scale: 1.2,
                            child: Checkbox(
                              value: _agreed,
                              onChanged: (v) => setState(() => _agreed = v ?? false),
                              activeColor: AppColors.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(child: Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text('Saya menyetujui Syarat & Ketentuan dan Kebijakan Privasi KosSmart',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontFamily: 'Inter')),
                          )),
                        ],
                      ),
                      const SizedBox(height: 20),

                      Consumer<AuthProvider>(
                        builder: (_, auth, __) => PrimaryButton(
                          text: 'Daftar Sekarang',
                          isLoading: auth.isLoading,
                          onPressed: _register,
                          icon: Icons.person_add_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sudah punya akun? ', style: TextStyle(
                    fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Inter',
                  )),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                    child: const Text('Masuk', style: TextStyle(
                      fontSize: 14, color: AppColors.primary,
                      fontWeight: FontWeight.w700, fontFamily: 'Inter',
                    )),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text, style: const TextStyle(
    fontSize: 13, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, fontFamily: 'Inter',
  ));
}