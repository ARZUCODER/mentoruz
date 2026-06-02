import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  Future<void> _launchPlayStore() async {
    // Ilovangizning Play Market havolasini shu yerga qo'ying
    final Uri url = Uri.parse('https://play.google.com/store/apps/details?id=com.arzucoder.mentoruz');
    if (!await launchUrl(url)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.school, color: AppColors.primaryBlue, size: 30),
            SizedBox(width: 10),
            Text(
              "MentorUz",
              style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          // Faqat katta ekranlarda ko'rinadi
          if (MediaQuery.of(context).size.width > 600) ...[
            TextButton(onPressed: () => context.push('/privacy'), child: const Text("Privacy")),
            TextButton(onPressed: () => context.push('/terms'), child: const Text("Terms")),
          ]
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HERO SECTION
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryBlue, AppColors.primaryBlue.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    "MentorUz",
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Talabalar va o'qituvchilar uchun\nzamonaviy ta'lim ekotizimi",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      // Play Market Tugmasi
                      ElevatedButton.icon(
                        onPressed: _launchPlayStore,
                        icon: const Icon(Icons.android),
                        label: const Text("YUKLAB OLISH (APP)"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryBlue,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                        ),
                      ),
                      // Demo Versiya Tugmasi (Login oynasiga Demo flag bilan boradi)
                      ElevatedButton.icon(
                        onPressed: () => context.push('/login', extra: {'isDemo': true}),
                        icon: const Icon(Icons.web),
                        label: const Text("DEMO VERSIYA (WEB)"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // DELETE ACCOUNT SECTION (Play Market talabi)
            Container(
              padding: const EdgeInsets.all(40),
              width: double.infinity,
              color: Colors.white,
              child: Column(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 50, color: Colors.red),
                  const SizedBox(height: 10),
                  const Text(
                    "Hisobni o'chirish",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Agar siz mobil ilovadagi hisobingizni va ma'lumotlaringizni o'chirmoqchi bo'lsangiz, quyidagi havoladan foydalaning.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: () => context.push('/delete-account'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                    child: const Text("HISOBNI O'CHIRISH SAHIFASI"),
                  ),
                ],
              ),
            ),

            // FOOTER LINKS
            Container(
              color: Colors.grey[100],
              padding: const EdgeInsets.all(30),
              width: double.infinity,
              child: Column(
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 20,
                    children: [
                      TextButton(onPressed: () => context.push('/privacy'), child: const Text("Maxfiylik Siyosati")),
                      TextButton(onPressed: () => context.push('/terms'), child: const Text("Foydalanish Shartlari")),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text("© 2026 MentorUz. Barcha huquqlar himoyalangan.", style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}