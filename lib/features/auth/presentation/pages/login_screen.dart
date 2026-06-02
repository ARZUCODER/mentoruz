import 'package:flutter/gestures.dart'; // Linklar bosilishi uchun kerak
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  final bool isDemo;
  const LoginScreen({super.key, this.isDemo = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  // Yangi qo'shilgan o'zgaruvchi: Rozilik holati (Default: true)
  bool _isTermsAccepted = true;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // --- GOOGLE ORQALI KIRISH ---
  Future<void> _handleGoogleLogin() async {
    if (widget.isDemo) return;

    // 1. Rozilik tekshiruvi
    if (!_isTermsAccepted) {
      _showError("Davom etish uchun Shartlar va Maxfiylik siyosatiga rozilik bildiring.");
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        // Default rol endi 'child' (talaba) bo'ladi, chunki toggle olib tashlandi
        await _authService.saveUserRole(user, 'child');

        if (mounted) context.go('/home');
      }
    } catch (e) {
      if (mounted) _showError("Google xatosi: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- EMAIL ORQALI KIRISH ---
  Future<void> _handleEmailLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError("Email va parolni kiriting");
      return;
    }

    // 1. Rozilik tekshiruvi
    if (!_isTermsAccepted) {
      _showError("Davom etish uchun Shartlar va Maxfiylik siyosatiga rozilik bildiring.");
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim()
      );

      if (mounted) context.go('/home');

    } catch (e) {
      if (mounted) _showError("Login xatosi: $e");
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // --- DEMO BADGE ---
                  if (widget.isDemo)
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(20)),
                      child: const Text("DEMO REJIM (WEB)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),

                  const SizedBox(height: 10),

                  // LOGO
                  Container(
                    height: 100, width: 100,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.rectangle, boxShadow: [BoxShadow(color: AppColors.primaryBlue.withOpacity(0.3), blurRadius: 20)]),
                    child: Image.asset('assets/icons/logo.png', fit: BoxFit.contain, errorBuilder: (_,__,___) => const Icon(Icons.school, size: 50, color: AppColors.primaryBlue)),
                  ),

                  const SizedBox(height: 20),
                  Text("MentorUz", style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryBlueDark)),
                  const SizedBox(height: 8),
                  Text("Tizimga kirish", style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 30),

                  // EMAIL INPUT
                  TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      filled: true, fillColor: const Color(0xFFE0E0E0),
                      prefixIcon: const Icon(Icons.email_outlined, color: Colors.grey),
                      hintText: "Email",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // PASSWORD INPUT
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      filled: true, fillColor: const Color(0xFFE0E0E0),
                      prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                      hintText: "Parol",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --- TERMS & PRIVACY CHECKBOX (YANGI QO'SHILDI) ---
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 24,
                        width: 24,
                        child: Checkbox(
                          value: _isTermsAccepted,
                          activeColor: AppColors.primaryBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          onChanged: (bool? value) {
                            setState(() {
                              _isTermsAccepted = value ?? false;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(color: Colors.grey[700], fontSize: 13, height: 1.4),
                            children: [
                              const TextSpan(text: "Men "),
                              TextSpan(
                                text: "Foydalanish shartlari",
                                style: const TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    context.push('/terms');
                                  },
                              ),
                              const TextSpan(text: " va "),
                              TextSpan(
                                text: "Maxfiylik siyosati",
                                style: const TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    context.push('/privacy');
                                  },
                              ),
                              const TextSpan(text: " bilan tanishib chiqdim va roziman."),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // KIRISH TUGMASI
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleEmailLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        // Agar checkbox belgilanmagan bo'lsa, tugma rangi xira bo'ladi
                        disabledBackgroundColor: AppColors.primaryBlue.withOpacity(0.5),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text("KIRISH", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // --- GOOGLE TUGMASI (DEMO EMAS) ---
                  if (!widget.isDemo) ...[
                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey[400])),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text("YOKI", style: TextStyle(color: Colors.grey[500], fontSize: 12))),
                        Expanded(child: Divider(color: Colors.grey[400])),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: OutlinedButton(
                        onPressed: _handleGoogleLogin,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade400),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/icons/google.png', height: 24, width: 24, errorBuilder: (_,__,___) => const Icon(Icons.g_mobiledata, size: 24)),
                            const SizedBox(width: 12),
                            Text("Google orqali kirish", style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                  // RO'YXATDAN O'TISH
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Akkaunt yo'qmi? ", style: TextStyle(color: Colors.grey[600])),
                      GestureDetector(
                        onTap: () => context.push('/register'),
                        child: const Text("Ro'yxatdan o'tish", style: TextStyle(color: AppColors.primaryBlueDark, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}