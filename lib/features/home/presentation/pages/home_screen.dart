import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/premium_feature_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    // Ismni olish (agar DisplayName bo'lmasa "Talaba" deb chiqadi)
    final String userName = user?.displayName?.split(' ').first ?? "Talaba";

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
          // Orqa fondagi xira logotip
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(40.0),
                  child: Image.asset(
                    'assets/icons/logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.school, size: 200, color: AppColors.primaryBlue),
                  ),
                ),
              ),
            ),
          ),

          Column(
            children: [
              // --- HEADER QISMI ---
              Container(
                padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 30),
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("MentorUz",
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white.withOpacity(0.9),
                                letterSpacing: 1.2)),
                        const SizedBox(height: 5),
                        Text("Salom, $userName 👋",
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Row(
                      children: [
                        // QR Kod scanerga tez o'tish (Talaba uchun)
                        InkWell(
                          onTap: () => context.push('/child-pairing'),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle),
                            child: const Icon(Icons.qr_code_scanner,
                                color: Colors.white, size: 24),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Profilga o'tish
                        InkWell(
                          onTap: () => context.push('/profile'),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.white,
                            backgroundImage: user?.photoURL != null
                                ? NetworkImage(user!.photoURL!)
                                : null,
                            child: user?.photoURL == null
                                ? const Icon(Icons.person,
                                color: AppColors.primaryBlue)
                                : null,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),

              // --- KARTALAR RO'YXATI ---
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // 1. OTA-ONA NAZORATI (Yuqoriga ko'chirildi)
                    PremiumFeatureCard(
                      title: "OTA-ONA NAZORATI",
                      subtitle: "Farzandlar nazorati va statistikasi",
                      icon: Icons.family_restroom,
                      onTap: () => context.push('/parent-dashboard'),
                    ),

                    // 2. PHONE BREAK (Yuqoriga ko'chirildi)
                    PremiumFeatureCard(
                      title: "PHONE BREAK",
                      subtitle: "Ilova vaqti va nazorat",
                      icon: Icons.analytics,
                      onTap: () => context.push('/analytics'),
                    ),

                    // 3. STRESSNI BOSHQARISH
                    PremiumFeatureCard(
                      title: "STRESSNI BOSHQARISH",
                      subtitle: "Stress testi va motivatsiya",
                      icon: Icons.self_improvement,
                      onTap: () => context.push('/stress-management'),
                    ),

                    // 4. SOG'LOM NIGOH
                    PremiumFeatureCard(
                      title: "SOG'LOM NIGOH",
                      subtitle: "Mashqlar, ranglar va ozuqa",
                      icon: Icons.remove_red_eye,
                      onTap: () => context.push('/eye-menu'),
                    ),

                    // 5. ECOFOOD AI
                    PremiumFeatureCard(
                      title: "ECOFOOD AI",
                      subtitle: "Taom tahlili va kaloriya",
                      icon: Icons.eco,
                      onTap: () => context.push('/ecofood'),
                    ),

                    // 6. ZAMONAMIZ YETUKLARI
                    PremiumFeatureCard(
                      title: "ZAMONAMIZ YETUKLARI",
                      subtitle: "Professorlar bilan aloqa",
                      icon: Icons.people_alt,
                      onTap: () => context.push('/modern-leaders'),
                    ),

                    // 7. MASHHURLAR ODATLARI
                    PremiumFeatureCard(
                      title: "MASHHURLAR ODATLARI",
                      subtitle: "Muvaffaqiyat sirlari",
                      icon: Icons.history_edu,
                      onTap: () => context.push('/famous-habits'),
                    ),

                    // 8. TANA INDEKSI (BMI)
                    PremiumFeatureCard(
                      title: "TANA INDEKSI (BMI)",
                      subtitle: "Vazn va tana turi tahlili",
                      icon: Icons.accessibility_new,
                      onTap: () => context.push('/bmi'),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}