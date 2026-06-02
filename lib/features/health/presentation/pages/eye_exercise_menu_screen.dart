import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';

class EyeExerciseMenuScreen extends StatelessWidget {
  const EyeExerciseMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("SOG'LOM NIGOH")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildMenuCard(
            context,
            title: "KO'Z MASHQLARI",
            subtitle: "Nigohni qaratish, aylantirish va dam oldirish mashqlari.",
            icon: Icons.remove_red_eye,
            color: Colors.blue.shade100,
            route: '/eye-exercises-active',
          ),
          _buildMenuCard(
            context,
            title: "RANGLAR TERAPIYASI",
            subtitle: "Yashil va boshqa tinchlantiruvchi ranglar bilan davolash.",
            icon: Icons.color_lens,
            color: Colors.green.shade100,
            route: '/eye-colors',
          ),
          _buildMenuCard(
            context,
            title: "KO'Z UCHUN OZUQA",
            subtitle: "Ko'rish qobiliyatini mustahkamlash uchun foydali mahsulotlar.",
            icon: Icons.restaurant_menu,
            color: Colors.orange.shade100,
            route: '/eye-nutrition',
          ),
          // YANGI QO'SHILGAN KARTA
          _buildMenuCard(
            context,
            title: "TAVSIYAVIY MASLAHATLAR",
            subtitle: "Gigiena, zararli odatlar va muhim eslatmalar.",
            icon: Icons.tips_and_updates,
            color: Colors.purple.shade100,
            route: '/eye-tips',
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context,
      {required String title,
        required String subtitle,
        required IconData icon,
        required Color color,
        required String route}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => context.push(route),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [Colors.white, color.withOpacity(0.5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 40, color: AppColors.primaryBlue),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlueDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey[700], fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}