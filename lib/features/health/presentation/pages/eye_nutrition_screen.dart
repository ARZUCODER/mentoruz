import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class EyeNutritionScreen extends StatelessWidget {
  const EyeNutritionScreen({super.key});

  final List<Map<String, String>> _foods = const [
    {
      "name": "Sabzi",
      "vitamin": "Vitamin A",
      "desc": "Ko'rish o'tkirligini oshiradi va qorong'uda ko'rishni yaxshilaydi. Tarkibida beta-karotin mavjud."
    },
    {
      "name": "Baliq (Losos)",
      "vitamin": "Omega-3",
      "desc": "Ko'z to'r pardasini himoya qiladi va ko'z qurishining oldini oladi."
    },
    {
      "name": "Ismaloq (Shpinat)",
      "vitamin": "Lutein va Zeaksantin",
      "desc": "Zararli ultrabinafsha nurlardan himoya qiladi va katarakta xavfini kamaytiradi."
    },
    {
      "name": "Tuxum",
      "vitamin": "Rux (Zinc)",
      "desc": "Tungi ko'rishni yaxshilaydi va ko'z kasalliklarining oldini olishga yordam beradi."
    },
    {
      "name": "Yong'oq va Bodom",
      "vitamin": "Vitamin E",
      "desc": "Ko'z hujayralarini qarishdan va zararlanishdan himoya qiladi."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ko'z Uchun Ozuqa")),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _foods.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final food = _foods[index];
          return Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.restaurant, color: Colors.orange),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          food['name']!,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryBlueDark),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            food['vitamin']!,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(food['desc']!, style: TextStyle(color: Colors.grey[700])),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}