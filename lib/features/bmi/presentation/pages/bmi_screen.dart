import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/theme/app_colors.dart';

class BmiScreen extends StatefulWidget {
  const BmiScreen({super.key});

  @override
  State<BmiScreen> createState() => _BmiScreenState();
}

class _BmiScreenState extends State<BmiScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();

  double? _bmiResult;
  String _bmiCategory = "";
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _calculateBmi() {
    final double weight = double.tryParse(_weightController.text) ?? 0;
    final double height = double.tryParse(_heightController.text) ?? 0;

    if (weight > 0 && height > 0) {
      FocusScope.of(context).unfocus(); // Klaviaturani yashirish

      double heightInMeters = height / 100;
      double bmi = weight / (heightInMeters * heightInMeters);

      String category;
      int tabIndex;

      if (bmi < 18.5) {
        category = "Vazn yetishmovchiligi (Ektomorf)";
        tabIndex = 0;
      } else if (bmi < 24.9) {
        category = "Normal vazn (Mezomorf)";
        tabIndex = 1;
      } else {
        category = "Ortiqcha vazn (Endomorf)";
        tabIndex = 2;
      }

      _tabController.animateTo(tabIndex); // Avtomatik tabga o'tish

      setState(() {
        _bmiResult = bmi;
        _bmiCategory = category;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tana Indeksi (BMI)")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Input Card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _weightController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Vazn (kg)", border: OutlineInputBorder()))),
                        const SizedBox(width: 15),
                        Expanded(child: TextField(controller: _heightController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Bo'y (sm)", border: OutlineInputBorder()))),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _calculateBmi,
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: Colors.white),
                        child: const Text("HISOBLASH"),
                      ),
                    )
                  ],
                ),
              ),
            ),

            if (_bmiResult != null)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 20),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: AppColors.primaryBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    Text("BMI: ${_bmiResult!.toStringAsFixed(1)}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                    Text(_bmiCategory, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

            const SizedBox(height: 10),
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primaryBlue,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppColors.primaryBlue,
              tabs: const [Tab(text: "Ektomorf"), Tab(text: "Mezomorf"), Tab(text: "Endomorf")],
            ),
            SizedBox(
              height: 300,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTypeInfo("Ektomorf", "Ozg'in, uzun bo'yli.", "Ko'proq ovqatlanish va og'ir atletika."),
                  _buildTypeInfo("Mezomorf", "Atletik, mushakdor.", "Kardio va kuch mashqlari balansi."),
                  _buildTypeInfo("Endomorf", "To'lishga moyil.", "Parhez va ko'proq kardio."),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTypeInfo(String title, String desc, String advice) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(desc),
            const SizedBox(height: 20),
            const Text("Maslahat:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(advice, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}