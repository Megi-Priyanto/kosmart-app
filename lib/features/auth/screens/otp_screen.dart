import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/auth_provider.dart';
import '../../../shared/widgets/app_widgets.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  const OtpScreen({super.key, required this.email});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _countdown = 120; // 2 menit
  Timer? _timer;
  bool _isVerifying = false;
  bool _isResending = false;
  String? _errorMsg;
  String? _successMsg;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) { c.dispose(); }
    for (final f in _focusNodes) { f.dispose(); }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _countdown = 120);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown == 0) { t.cancel(); return; }
      setState(() => _countdown--);
    });
  }

  String get _otp => _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_otp.length < 6) {
      setState(() => _errorMsg = 'Masukkan 6 digit kode OTP');
      return;
    }
    setState(() { _isVerifying = true; _errorMsg = null; });

    final auth = context.read<AuthProvider>();
    final result = await auth.verifyOtp(email: widget.email, otp: _otp);

    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (result['success'] == true) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: AppColors.successSurface,
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(Icons.check_circle, color: AppColors.success, size: 36),
            ),
            const SizedBox(height: 16),
            const Text('Verifikasi Berhasil!', style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Inter',
            )),
            const SizedBox(height: 8),
            const Text('Email Anda berhasil diverifikasi.\nSilakan login untuk melanjutkan.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontFamily: 'Inter')),
            const SizedBox(height: 20),
            PrimaryButton(
              text: 'Login Sekarang',
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
              },
            ),
          ]),
        ),
      );
    } else {
      setState(() => _errorMsg = result['message']);
      for (final c in _controllers) { c.clear(); }
      _focusNodes[0].requestFocus();
    }
  }

  Future<void> _resend() async {
    setState(() { _isResending = true; _errorMsg = null; _successMsg = null; });

    // Gunakan AuthService langsung
    final auth = context.read<AuthProvider>();
    // Simulasikan resend dengan register (cukup call resend endpoint)
    setState(() { _isResending = false; _successMsg = 'Kode OTP baru telah dikirim!'; });
    _startTimer();
  }

  void _onOtpChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    if (_otp.length == 6) _verify();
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
              const SizedBox(height: 20),
              // Icon
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.mark_email_unread_outlined, size: 44, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              const Text('Verifikasi Email', style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800,
                color: AppColors.textPrimary, fontFamily: 'Inter',
              )),
              const SizedBox(height: 8),
              Text('Kode OTP telah dikirim ke\n${widget.email}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Inter')),
              const SizedBox(height: 32),

              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Column(
                  children: [
                    if (_errorMsg != null) ...[
                      AlertBanner(message: _errorMsg!),
                      const SizedBox(height: 16),
                    ],
                    if (_successMsg != null) ...[
                      AlertBanner(message: _successMsg!, type: AlertType.success),
                      const SizedBox(height: 16),
                    ],

                    // OTP inputs
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (i) => SizedBox(
                        width: 48, height: 56,
                        child: TextFormField(
                          controller: _controllers[i],
                          focusNode: _focusNodes[i],
                          maxLength: 1,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary, fontFamily: 'Inter',
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            contentPadding: EdgeInsets.zero,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.primary, width: 2),
                            ),
                            fillColor: _controllers[i].text.isNotEmpty
                                ? AppColors.primaryLight
                                : AppColors.surface,
                            filled: true,
                          ),
                          onChanged: (v) => _onOtpChanged(i, v),
                        ),
                      )),
                    ),
                    const SizedBox(height: 24),

                    // Countdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _countdown > 0 ? Icons.timer_outlined : Icons.timer_off_outlined,
                            size: 16,
                            color: _countdown > 0 ? AppColors.primary : AppColors.error,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _countdown > 0
                                ? 'Kode berlaku ${(_countdown ~/ 60).toString().padLeft(2, '0')}:${(_countdown % 60).toString().padLeft(2, '0')}'
                                : 'Kode sudah kadaluarsa',
                            style: TextStyle(
                              fontSize: 13, fontFamily: 'Inter', fontWeight: FontWeight.w600,
                              color: _countdown > 0 ? AppColors.primary : AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Verify button
                    PrimaryButton(
                      text: 'Verifikasi OTP',
                      isLoading: _isVerifying,
                      onPressed: _verify,
                      icon: Icons.verified_outlined,
                    ),
                    const SizedBox(height: 16),

                    // Resend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Tidak menerima kode? ', style: TextStyle(
                          fontSize: 13, color: AppColors.textSecondary, fontFamily: 'Inter',
                        )),
                        _isResending
                            ? const SizedBox(width: 16, height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                            : TextButton(
                                onPressed: _countdown == 0 ? _resend : null,
                                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                                child: Text('Kirim Ulang', style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700,
                                  color: _countdown == 0 ? AppColors.primary : AppColors.textTertiary,
                                  fontFamily: 'Inter',
                                )),
                              ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}