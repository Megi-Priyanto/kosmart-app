import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/auth_provider.dart';
import '../../../shared/widgets/app_widgets.dart';
import 'register_screen.dart';
import 'otp_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  String? _errorMsg;
  bool _emailUnverified = false;
  String? _unverifiedEmail;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _errorMsg = null; _emailUnverified = false; });

    final auth = context.read<AuthProvider>();
    final result = await auth.login(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      Navigator.pushReplacementNamed(context, '/main');
    } else {
      setState(() {
        _emailUnverified = result['email_unverified'] == true;
        _unverifiedEmail = result['email'];
        _errorMsg = _emailUnverified ? null : result['message'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // ── Logo ──────────────────────────────────────────────────────
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.cardShadow,
                ),
                child: const Icon(
                  Icons.home_rounded,
                  size: 44, color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              const Text('KosSmart', style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.w800,
                color: AppColors.textPrimary, fontFamily: 'Inter',
              )),
              const SizedBox(height: 6),
              const Text('Sistem Manajemen Kos Modern', style: TextStyle(
                fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Inter',
              )),
              const SizedBox(height: 36),

              // ── Card Login ────────────────────────────────────────────────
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
                      const Text('Selamat Datang', style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary, fontFamily: 'Inter',
                      )),
                      const SizedBox(height: 4),
                      const Text('Silakan masuk ke akun Anda', style: TextStyle(
                        fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Inter',
                      )),
                      const SizedBox(height: 24),

                      // Error banner
                      if (_errorMsg != null) ...[
                        AlertBanner(message: _errorMsg!),
                        const SizedBox(height: 16),
                      ],

                      // Email unverified banner
                      if (_emailUnverified) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.warningSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(children: [
                                Icon(Icons.mark_email_unread_outlined, color: AppColors.primaryDark, size: 18),
                                SizedBox(width: 8),
                                Text('Email belum diverifikasi', style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary, fontFamily: 'Inter',
                                )),
                              ]),
                              const SizedBox(height: 6),
                              const Text('Akun Anda belum diverifikasi. Silakan verifikasi email untuk melanjutkan.',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontFamily: 'Inter')),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () => Navigator.push(context, MaterialPageRoute(
                                    builder: (_) => OtpScreen(email: _unverifiedEmail ?? ''),
                                  )),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: AppColors.primary),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                  ),
                                  child: const Text('Verifikasi Email', style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600,
                                    color: AppColors.primary, fontFamily: 'Inter',
                                  )),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Email field
                      const Text('Alamat Email', style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary, fontFamily: 'Inter',
                      )),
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

                      // Password field
                      const Text('Password', style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary, fontFamily: 'Inter',
                      )),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        style: const TextStyle(fontSize: 14, fontFamily: 'Inter', color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Masukkan password Anda',
                          prefixIcon: const Icon(Icons.lock_outline, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              size: 20, color: AppColors.textTertiary),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Password wajib diisi';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Forgot password
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen(),
                          )),
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                          child: const Text('Lupa Password?', style: TextStyle(
                            fontSize: 13, color: AppColors.primary,
                            fontWeight: FontWeight.w600, fontFamily: 'Inter',
                          )),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Login button
                      Consumer<AuthProvider>(
                        builder: (_, auth, __) => PrimaryButton(
                          text: 'Masuk',
                          isLoading: auth.isLoading,
                          onPressed: _login,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Register link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Belum punya akun? ', style: TextStyle(
                    fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Inter',
                  )),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const RegisterScreen(),
                    )),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                    child: const Text('Daftar Sekarang', style: TextStyle(
                      fontSize: 14, color: AppColors.primary,
                      fontWeight: FontWeight.w700, fontFamily: 'Inter',
                    )),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('© ${DateTime.now().year} KosSmart. All rights reserved.',
                style: const TextStyle(fontSize: 12, color: AppColors.textTertiary, fontFamily: 'Inter')),
            ],
          ),
        ),
      ),
    );
  }
}