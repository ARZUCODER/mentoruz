import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'stress_tests_screen.dart'; // Yangi test oynasini import qildik

class StressManagementScreen extends StatefulWidget {
  const StressManagementScreen({super.key});

  @override
  State<StressManagementScreen> createState() => _StressManagementScreenState();
}

class _StressManagementScreenState extends State<StressManagementScreen> with TickerProviderStateMixin {
  // --- 1. MOTIVATSIYA UCHUN O'ZGARUVCHILAR ---
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  int _currentQuoteIndex = 0;
  Timer? _quoteTimer;

  final List<String> _quotes = [
    "Harakat qiling, natija bo'ladi.",
    "Bugungi og'riq - ertangi kuch.",
    "Tinchlaning, hammasi yaxshi bo'ladi.",
    "Chuqur nafas oling va tabassum qiling.",
    "Siz kuchlisiz!",
    "Muammolar - o'sish uchun imkoniyat.",
    "Hayot go'zal, har lahzadan zavqlaning."
  ];

  // --- 2. NAFAS MASHQI UCHUN O'ZGARUVCHILAR ---
  late AnimationController _breathingController;
  late Animation<double> _breathingAnimation;
  String _instruction = "Nafas Oling";

  @override
  void initState() {
    super.initState();

    // 1. Motivatsiya animatsiyasi (Fade)
    _fadeController = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _startQuoteCycle();

    // 2. Nafas mashqi animatsiyasi (Scale)
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4), // 4 soniya kirish, 4 soniya chiqish
    )..repeat(reverse: true);

    _breathingAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );

    _breathingController.addListener(() {
      if (_breathingController.status == AnimationStatus.forward) {
        setState(() => _instruction = "Nafas Oling");
      } else if (_breathingController.status == AnimationStatus.reverse) {
        setState(() => _instruction = "Nafas Chiqaring");
      }
    });
  }

  void _startQuoteCycle() {
    _fadeController.forward();
    _quoteTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      _fadeController.reverse().then((_) {
        if (mounted) {
          setState(() {
            _currentQuoteIndex = (_currentQuoteIndex + 1) % _quotes.length;
          });
          _fadeController.forward();
        }
      });
    });
  }

  @override
  void dispose() {
    _quoteTimer?.cancel();
    _fadeController.dispose();
    _breathingController.dispose();
    super.dispose();
  }

  // YANGILANGAN QISM: Yangi testlar oynasiga o'tish
  void _startStressTest() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const StressTestsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Stressni Boshqarish")),
      body: Column(
        children: [
          // --- 1. QISM: MOTIVATSION SO'ZLAR (TEPADA) ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            color: AppColors.primaryBlue.withOpacity(0.05),
            height: 120, // Balandlik belgilaymiz
            alignment: Alignment.center,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                _quotes[_currentQuoteIndex],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                  color: AppColors.primaryBlueDark,
                ),
              ),
            ),
          ),

          const Spacer(), // O'rtaga joy tashlash

          // --- 2. QISM: NAFAS MASHQI ANIMATSIYASI (O'RTADA) ---
          AnimatedBuilder(
            animation: _breathingAnimation,
            builder: (context, child) {
              return Container(
                width: 200 * _breathingAnimation.value,
                height: 200 * _breathingAnimation.value,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 160 * _breathingAnimation.value, // Ichki aylana
                    height: 160 * _breathingAnimation.value,
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.6),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryBlue.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 5,
                        )
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _instruction,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),
          const Text(
            "Ritmga rioya qiling va tinchlaning",
            style: TextStyle(color: Colors.grey),
          ),

          const Spacer(), // Pastga joy tashlash

          // --- 3. QISM: STRESS TEST TUGMASI (PASTDA) ---
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: ElevatedButton.icon(
              onPressed: _startStressTest,
              icon: const Icon(Icons.assignment),
              label: const Text("STRESS DARAJASINI ANIQLASH TESTI"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}