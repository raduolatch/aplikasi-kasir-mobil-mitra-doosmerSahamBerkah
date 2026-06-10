import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController(text: 'admin');
  final _passCtrl = TextEditingController(text: 'admin123');
  String _role    = 'admin';
  bool _loading   = false;

  void _setRole(String r) {
    setState(() {
      _role = r;
      _userCtrl.text = r == 'admin' ? 'admin'  : 'kasir1';
      _passCtrl.text = r == 'admin' ? 'admin123' : 'kasir123';
    });
  }

  Future<void> _login() async {
    setState(() => _loading = true);
    final ok = await AuthController.to.login(_userCtrl.text.trim(), _passCtrl.text);
    if (!ok) {
      Get.snackbar('Gagal', 'Username atau password salah',
          backgroundColor: AppColors.redBg,
          colorText: AppColors.red,
          snackPosition: SnackPosition.TOP);
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient overlay
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.4, 0),
                radius: 1.2,
                colors: [Color(0x143B82F6), Color(0xFF0F1117)],
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                width: 380,
                padding: const EdgeInsets.all(36),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 80, offset: Offset(0, 24))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo + title
                    Row(
                      children: [
                        Container(
                          width: 42, height: 42,
                          decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(8)),
                          child: const Center(child: Text('🚗', style: TextStyle(fontSize: 22))),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Doorsmeer POS', style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text)),
                            Text('Sistem Kasir Cuci Mobil', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text3)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Masuk untuk melanjutkan', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text3)),
                    const SizedBox(height: 20),

                    // Role switcher
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.bg2,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: ['admin', 'kasir'].map((r) => Expanded(
                          child: GestureDetector(
                            onTap: () => _setRole(r),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: _role == r ? AppColors.surface2 : Colors.transparent,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                r == 'admin' ? 'Admin' : 'Kasir',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _role == r ? AppColors.text : AppColors.text3,
                                ),
                              ),
                            ),
                          ),
                        )).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Username
                    Text('USERNAME', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.text2, letterSpacing: 0.5)),
                    const SizedBox(height: 5),
                    TextField(
                      controller: _userCtrl,
                      style: GoogleFonts.dmSans(color: AppColors.text, fontSize: 13),
                      decoration: const InputDecoration(hintText: 'Username'),
                    ),
                    const SizedBox(height: 14),

                    // Password
                    Text('PASSWORD', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.text2, letterSpacing: 0.5)),
                    const SizedBox(height: 5),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      style: GoogleFonts.dmSans(color: AppColors.text, fontSize: 13),
                      decoration: const InputDecoration(hintText: 'Password'),
                      onSubmitted: (_) => _login(),
                    ),
                    const SizedBox(height: 20),

                    // Login button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: _loading
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text('Masuk →', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Credential hint
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bg2,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(text: TextSpan(
                            style: GoogleFonts.spaceMono(fontSize: 11, color: AppColors.text3),
                            children: const [
                              TextSpan(text: 'Admin: '),
                              TextSpan(text: 'admin', style: TextStyle(color: AppColors.accent)),
                              TextSpan(text: ' / '),
                              TextSpan(text: 'admin123', style: TextStyle(color: AppColors.accent)),
                            ],
                          )),
                          const SizedBox(height: 2),
                          RichText(text: TextSpan(
                            style: GoogleFonts.spaceMono(fontSize: 11, color: AppColors.text3),
                            children: const [
                              TextSpan(text: 'Kasir: '),
                              TextSpan(text: 'kasir1', style: TextStyle(color: AppColors.accent)),
                              TextSpan(text: ' / '),
                              TextSpan(text: 'kasir123', style: TextStyle(color: AppColors.accent)),
                            ],
                          )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}
