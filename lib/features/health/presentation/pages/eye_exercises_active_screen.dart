import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';

class EyeExercisesActiveScreen extends StatefulWidget {
  const EyeExercisesActiveScreen({super.key});

  @override
  State<EyeExercisesActiveScreen> createState() => _EyeExercisesActiveScreenState();
}

class _EyeExercisesActiveScreenState extends State<EyeExercisesActiveScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // Barcha 9 ta mashq ma'lumotlari (LOTIN tilida)
  final List<Map<String, String>> _exercises = [
    {
      "title": "1-mashq. «Ko'z qisish»", // Asl nomi Jmurki (ruscha o'yin), ma'nosi ko'z qisish
      "desc": "Ko'zlarni mahkam yumib, 3–5 soniya davomida shu holatda ushlab turing. So'ng ko'zlarni oching.",
      "repeat": "Mashqni 6–8 marta takrorlang.",
      "image": "assets/eye_exercises/1.png"
    },
    {
      "title": "2-mashq. «Burun ko'prigi»",
      "desc": "2–3 soniya davomida to'g'ri oldinga qarab turing. So'ng barmoqni burunga yaqinlashtirib, ko'z qorachiqlarini bor kuchi bilan burun ko'prigi tomon jamlang va 3–5 soniya ushlab turing.",
      "repeat": "Mashqni 10–12 marta takrorlang.",
      "image": "assets/eye_exercises/2.png"
    },
    {
      "title": "3-mashq. «Pol – shift – devorlar»",
      "desc": "Bosh holatini o'zgartirmasdan, qarashni sekin-asta poldan shiftga, o'ngga, chapga va yana orqaga ko'chirib boring.",
      "repeat": "Mashqni 8–12 marta takrorlang.",
      "image": "assets/eye_exercises/3.png"
    },
    {
      "title": "4-mashq. «Pardalar»",
      "desc": "Tez va yengil tarzda ko'zni yumib-ochib (pirpiratib) turing. Ushbu mashq ko'z sohasida qon aylanishini yaxshilaydi.",
      "repeat": "2 daqiqa davomida bajaring.",
      "image": "assets/eye_exercises/4.png"
    },
    {
      "title": "5-mashq. «Soatlar»",
      "desc": "Qarashni turli yo'nalishlarda aylantiring: avvalo soat millari yo'nalishi bo'yicha, so'ng soat millari yo'nalishiga qarshi.",
      "repeat": "Ko'z mushaklarini mustahkamlaydi.",
      "image": "assets/eye_exercises/5.png"
    },
    {
      "title": "6-mashq. «Ko'zlar bilan o'q otamiz»",
      "desc": "Qarashni yuqori-chap, past-o'ng va aksincha yo'nalishlarga qo'ying. Ko'zlar ochiq yoki yopiq bo'lishi mumkin – qaysi holatda qulay bo'lsa shu holatda bajaring.",
      "repeat": "Bir necha marta takrorlang.",
      "image": "assets/eye_exercises/6.png"
    },
    {
      "title": "7-mashq. «Hayrat»",
      "desc": "Ko'zlarni 5 soniya davomida mahkam yumib, so'ng keng oching. Ushbu uslub ko'z to'qimalari mushaklarini mustahkamlaydi va bo'shatadi.",
      "repeat": "Metabolizmni va qon aylanishini yaxshilaydi.",
      "image": "assets/eye_exercises/7.png"
    },
    {
      "title": "8-mashq. «Shisha orqali nuqta»",
      "desc": "Deraza oynasida bir nuqtani belgilab oling. Oyna orqali uzoqdagi bir obyektni bir necha soniya kuzating, so'ng qarashni oynadagi nuqtaga o'tkazing.",
      "repeat": "Mashqni 8–10 marta takrorlang.",
      "image": "assets/eye_exercises/8.png"
    },
    {
      "title": "9-mashq. «Massaj»",
      "desc": "Har bir qo'lning uchта barmog'i bilan yuqori ko'z qovog'iga yengil bosim bering, 1–2 soniyadan so'ng barmoqlarni olib tashlang.",
      "repeat": "Mashqni 3 marta takrorlang.",
      "image": "assets/eye_exercises/9.png"
    },
  ];

  void _nextPage() {
    if (_currentIndex < _exercises.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Mashqlar tugadi
      _showCompletionDialog();
    }
  }

  void _prevPage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 10),
            Text("Tabriklaymiz!", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          "Siz barcha ko'z mashqlarini muvaffaqiyatli yakunladingiz. Ko'zlaringiz sizdan minnatdor!",
          textAlign: TextAlign.center,
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Dialogni yopish
                context.pop(); // Ekranda chiqish
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text("TUGATISH"),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("${_currentIndex + 1}-mashq / ${_exercises.length}"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // ProgressBar
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _exercises.length,
            backgroundColor: Colors.grey[200],
            color: AppColors.primaryBlue,
            minHeight: 6,
          ),

          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(), // Faqat tugma orqali o'tish
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemCount: _exercises.length,
              itemBuilder: (context, index) {
                final exercise = _exercises[index];
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Rasm Qismi
                      Container(
                        height: 250,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.asset(
                            exercise['image']!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.image_not_supported, size: 50, color: Colors.grey[400]),
                                  const SizedBox(height: 10),
                                  const Text("Rasm topilmadi", style: TextStyle(color: Colors.grey)),
                                  Text(exercise['image']!, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Sarlavha
                      Text(
                        exercise['title']!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlueDark,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Tavsif
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: AppColors.primaryBlue.withOpacity(0.1)),
                        ),
                        child: Text(
                          exercise['desc']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Takrorlash qismi
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.repeat, color: Colors.orange),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              exercise['repeat']!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Control Buttons
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Orqaga tugmasi
                if (_currentIndex > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _prevPage,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Colors.grey),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Oldingi", style: TextStyle(color: Colors.black54)),
                    ),
                  )
                else
                  const Expanded(child: SizedBox()), // Bo'sh joy

                const SizedBox(width: 20),

                // Keyingi tugmasi
                Expanded(
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    child: Text(
                      _currentIndex == _exercises.length - 1 ? "TUGATISH" : "KEYINGISI",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}