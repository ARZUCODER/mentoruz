import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';

// Asosiy Ro'yxat Ekrani
class ModernLeadersScreen extends StatelessWidget {
  const ModernLeadersScreen({super.key});

  final List<Map<String, String>> _leaders = const [
    {
      "name": "Prof. B. Abdullayev",
      "role": "ADPI Rektori",
      "image": "assets/images/rector.png", // Rasm bo'lmasa icon chiqadi
      "bio": "Pedagogika fanlari doktori, professor. O'zbekistonda zamonaviy ta'lim tizimini rivojlantirishga katta hissa qo'shgan olim. Uning rahbarligida institutda raqamli texnologiyalar joriy etildi.",
      "faq": "S: Talabalarga eng muhim maslahatingiz?\nJ: Doimiy izlanish va chet tillarini o'rganish.\n\nS: Muvaffaqiyat siri nimada?\nJ: Mehnat, intizom va vaqtni to'g'ri taqsimlash.",
      "email": "rektor@adpi.uz"
    },
    {
      "name": "Dr. A. Karimov",
      "role": "IT Markaz Rahbari",
      "image": "assets/images/it_head.png",
      "bio": "Sun'iy intellekt va dasturlash bo'yicha yetuk mutaxassis. Xalqaro IT loyihalarda ishtirok etgan va talabalar uchun 'Start-up' ekotizimini yaratgan.",
      "faq": "S: Dasturlashni nimadan boshlash kerak?\nJ: Algoritmlash asoslari va Python tilidan.\n\nS: Kelajak kasblari qaysilar?\nJ: AI mutaxassislari va Data Scientistlar.",
      "email": "it_center@adpi.uz"
    },
    {
      "name": "Dos. G. Olimova",
      "role": "Psixologiya kafedrasi mudiri",
      "image": "assets/images/psycho.png",
      "bio": "Yoshlar psixologiyasi bo'yicha 50 dan ortiq ilmiy ishlar muallifi. Talabalarni stressdan chiqarish bo'yicha maxsus metodikalar yaratgan.",
      "faq": "S: Stressdan qanday qutulish mumkin?\nJ: To'g'ri uyqu rejimi va sport.\n\nS: Motivatsiyani qanday saqlash kerak?\nJ: Katta maqsadlarni kichik qadamlarga bo'lish orqali.",
      "email": "psixolog@adpi.uz"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Zamonamiz Yetuklari")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _leaders.length,
        itemBuilder: (context, index) {
          final leader = _leaders[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: InkWell(
              onTap: () {
                // Batafsil oynaga o'tish
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ModernLeaderDetailScreen(leader: leader),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    // Rasm qismi
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                      backgroundImage: AssetImage(leader['image']!),
                      onBackgroundImageError: (_, __) => const Icon(Icons.person),
                      child: const Icon(Icons.person, color: AppColors.primaryBlue, size: 35),
                    ),
                    const SizedBox(width: 16),
                    // Matn qismi
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            leader['name']!,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            leader['role']!,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Batafsil Ma'lumot Ekrani
class ModernLeaderDetailScreen extends StatelessWidget {
  final Map<String, String> leader;

  const ModernLeaderDetailScreen({super.key, required this.leader});

  Future<void> _sendEmail(BuildContext context, String email) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Diqqat!"),
        content: const Text(
          "Ushbu insonning vaqti qadrli. Faqat muhim va dolzarb masalalar yuzasidan murojaat qiling.\n\nDavom etasizmi?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Bekor qilish"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text("Yozish"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final Uri emailLaunchUri = Uri(
        scheme: 'mailto',
        path: email,
        query: 'subject=MentorUz Ilovasi orqali murojaat',
      );

      try {
        // Mode externalApplication qilinmasa Gmail ochilmasligi mumkin
        await launchUrl(emailLaunchUri, mode: LaunchMode.externalApplication);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Email dasturi topilmadi yoki xatolik yuz berdi.")),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(leader['name']!)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Katta Rasm va Ism
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                    child: const Icon(Icons.person, size: 60, color: AppColors.primaryBlue),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    leader['name']!,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    leader['role']!,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Bio
            const Text("Tarjimai hol", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(
              leader['bio']!,
              style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
            ),
            const SizedBox(height: 30),

            // FAQ
            const Text("FAQ (Ko'p beriladigan savollar)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F9FF), // Och ko'k
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryBlue.withOpacity(0.2)),
              ),
              child: Text(
                leader['faq']!,
                style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic, height: 1.4),
              ),
            ),
            const SizedBox(height: 40),

            // Bog'lanish tugmasi
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () => _sendEmail(context, leader['email']!),
                icon: const Icon(Icons.email),
                label: const Text("BOG'LANISH (EMAIL)"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}