import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/theme/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  // --- 1. AKKAUNTNI O'CHIRISH UCHUN DIALOG ---
  Future<void> _showDeleteConfirmation(BuildContext context) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hisobni o'chirish", style: TextStyle(color: Colors.red)),
        content: const Text(
          "Sizning hisobingiz va barcha ma'lumotlaringiz butunlay o'chiriladi. Bu amalni ortga qaytarib bo'lmaydi.\n\nTasdiqlaysizmi?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Bekor qilish", style: TextStyle(color: Colors.grey)),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            )
          else
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx); // Dialogni yopish
                await _performDelete();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text("Ha, O'chirish", style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
    );
  }

  // --- 2. O'CHIRISH JARAYONI ---
  Future<void> _performDelete() async {
    setState(() => _isLoading = true);
    try {
      await _authService.deleteAccount();

      if (mounted) {
        // Muvaffaqiyatli o'chirildi -> Onboardingga yo'naltirish
        context.go('/onboarding');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Hisob muvaffaqiyatli o'chirildi")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
        // Agar "requires-recent-login" xatosi bo'lsa (xavfsizlik sababli),
        // foydalanuvchini login sahifasiga yuboramiz.
        if (e.toString().contains("qayta kiring")) {
          await _authService.signOut();
          context.go('/login');
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text("Profil", style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // --- HEADER QISMI (AVATAR) ---
                Container(
                  padding: const EdgeInsets.only(bottom: 30),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryBlue,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                          child: user?.photoURL == null
                              ? const Icon(Icons.person, size: 50, color: AppColors.primaryBlue)
                              : null,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user?.displayName ?? "Foydalanuvchi",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          user?.email ?? "",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // --- MENU TUGMALARI ---

                _buildProfileItem(Icons.edit, "Profilni tahrirlash", () {
                  context.push('/user-info');
                }),

                _buildProfileItem(Icons.qr_code, "QR Kod Ulanish", () {
                  context.push('/child-pairing');
                }),

                // YANGI: QR Kod haqida ma'lumot
                _buildProfileItem(Icons.security, "QR Kod va Xavfsizlik", () {
                  context.push('/pairing-info');
                }),

                const Divider(), // Ajratuvchi chiziq

                // YANGI: Maxfiylik siyosati (Ilova ichida ochiladi)
                _buildProfileItem(Icons.privacy_tip, "Maxfiylik Siyosati", () {
                  context.push('/privacy');
                }),

                // YANGI: Foydalanish shartlari (Ilova ichida ochiladi)
                _buildProfileItem(Icons.description, "Foydalanish Shartlari", () {
                  context.push('/terms');
                }),

                _buildProfileItem(Icons.info, "Ilova haqida", () {
                  showAboutDialog(
                      context: context,
                      applicationName: "MentorUz",
                      applicationVersion: "1.0.0",
                      applicationLegalese: "© 2024 Barcha huquqlar himoyalangan."
                  );
                }),

                const SizedBox(height: 20),

                // CHIQISH
                _buildProfileItem(Icons.logout, "Chiqish", () async {
                  await _authService.signOut();
                  if (context.mounted) context.go('/onboarding');
                }, isDestructive: true),

                // O'CHIRISH
                _buildProfileItem(Icons.delete_forever, "Akkauntni o'chirish", () {
                  _showDeleteConfirmation(context);
                }, isDestructive: true),

                const SizedBox(height: 30),
              ],
            ),
          ),

          // Loading ko'rsatish
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(child: CircularProgressIndicator()),
            )
        ],
      ),
    );
  }

  // --- TUGMA DIZAYNI ---
  Widget _buildProfileItem(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDestructive ? Colors.red.withOpacity(0.1) : AppColors.primaryBlue.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: isDestructive ? Colors.red : AppColors.primaryBlue),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDestructive ? Colors.red : Colors.black,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}