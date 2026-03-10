import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/auth_service.dart';
import '../../../shared/widgets/app_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _isLoading = false;
  String? _errorMsg;
  bool _sent = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; _errorMsg = null; });

    final result = await AuthService.forgotPassword(email: _emailCtrl.text.trim());

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _sent = true;
      } else {
        _errorMsg = result['message'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Row(children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.textPrimary),
                  padding: EdgeInsets.zero,
                ),
              ]),
              const SizedBox(height: 20),

              if (!_sent) ...[
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.lock_reset_outlined, size: 44, color: AppColors.primary),
                ),
                const SizedBox(height: 20),
                const Text('Lupa Password?', style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary, fontFamily: 'Inter',
                )),
                const SizedBox(height: 8),
                const Text('Masukkan email Anda dan kami akan mengirimkan link reset password',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Inter')),
                const SizedBox(height: 32),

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
                        const SizedBox(height: 24),
                        PrimaryButton(
                          text: 'Kirim Link Reset',
                          isLoading: _isLoading,
                          onPressed: _send,
                          icon: Icons.send_outlined,
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                // Success state
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.successSurface,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Icon(Icons.mark_email_read_outlined, size: 56, color: AppColors.success),
                ),
                const SizedBox(height: 24),
                const Text('Email Terkirim!', style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary, fontFamily: 'Inter',
                )),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.successSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.successBorder),
                  ),
                  child: Column(children: [
                    const Icon(Icons.check_circle_outline, color: AppColors.success, size: 28),
                    const SizedBox(height: 10),
                    Text('Link reset password telah dikirim ke\n${_emailCtrl.text}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: AppColors.success,
                        fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                    const SizedBox(height: 8),
                    const Text('Silakan cek inbox atau folder spam Anda',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontFamily: 'Inter')),
                  ]),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  text: 'Kembali ke Login',
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false),
                  icon: Icons.arrow_back,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}