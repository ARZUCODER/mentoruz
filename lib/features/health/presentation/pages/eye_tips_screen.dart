import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class EyeTipsScreen extends StatelessWidget {
  const EyeTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Foydali Maslahatlar")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoCard(
              title: "Gigiena va Kunlik Odatlar",
              icon: Icons.clean_hands,
              color: Colors.blue,
              content: [
                _buildRow("Masofa", "Kitob yoki telefonni ko'zdan kamida 30 sm uzoqlikda tuting."),
                _buildRow("Yorug'lik", "Xona yoritilishi yetarli bo'lsin, qorong'uda o'qimang."),
                _buildRow("20-20-20 Qoidasi", "Har 20 daqiqada 20 soniya davomida 20 fut (6 metr) uzoqlikka qarang."),
                _buildRow("Miltillash", "Ko'z qurib qolmasligi uchun tez-tez pirpiratib turing."),
                _buildRow("Uyqu", "Ko'zlar to'liq dam olishi uchun kamida 8 soat uxlang."),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              title: "Zarur Vitaminlar va Ozuqa",
              icon: Icons.restaurant,
              color: Colors.green,
              content: [
                _buildRow("Vitamin A (Sabzi, Qovoq)", "Tungi ko'rishni yaxshilaydi."),
                _buildRow("Omega-3 (Baliq, Yong'oq)", "Ko'z to'r pardasini oziqlantiradi."),
                _buildRow("Vitamin C (Limon, Kivi)", "Qon tomirlarini mustahkamlaydi."),
                _buildRow("Vitamin E (Bodom, Tuxum)", "Ko'z qarishini sekinlashtiradi."),
                _buildRow("Lutein (Ismaloq, Karam)", "Zararli nurlardan himoya qiladi."),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              title: "Zararli Mahsulotlar",
              icon: Icons.warning_amber_rounded,
              color: Colors.red,
              content: [
                _buildRow("Kofe", "Ko'z ichi bosimini oshirishi mumkin."),
                _buildRow("Tuz", "Suyuqlikni ushlab, shish paydo qiladi."),
                _buildRow("Shirinliklar", "Qon tomirlari va to'r pardaga salbiy ta'sir qiladi."),
                _buildRow("Yog'li ovqatlar", "Tomirlar tiqilib qolishiga olib keladi."),
                _buildRow("Alkogol va Tamaki", "Qon aylanishini buzadi va ko'rishni xiralashtiradi."),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              title: "Foydali Mashqlar",
              icon: Icons.fitness_center,
              color: Colors.orange,
              content: [
                _buildRow("Palming", "Iliq kaftlarni ko'z ustiga qo'yib dam oldirish."),
                _buildRow("Diqqatni jamlash", "Yaqin va uzoq buyumlarga navbatma-navbat qarash."),
                _buildRow("Aylantirish", "Ko'zlarni soat millari bo'ylab va unga qarshi aylantirish."),
                _buildRow("Sakkiz", "Ko'zlar bilan gorizontal 8 raqamini chizish."),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryBlue),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primaryBlue),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Muntazam ravishda (yiliga 1 marta) oftalmolog ko'rigidan o'tishni unutmang!",
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlueDark),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> content,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...content,
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: Colors.grey),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87, fontSize: 14),
                children: [
                  TextSpan(
                    text: "$label: ",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}