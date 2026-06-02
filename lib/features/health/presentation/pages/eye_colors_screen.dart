import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class EyeColorsScreen extends StatefulWidget {
  const EyeColorsScreen({super.key});

  @override
  State<EyeColorsScreen> createState() => _EyeColorsScreenState();
}

class _EyeColorsScreenState extends State<EyeColorsScreen> {
  Color _selectedColor = Colors.green;
  double _duration = 1.0; // daqiqa
  bool _isStarted = false;
  Timer? _timer;
  int _secondsLeft = 0;

  // Matnlar ko'rinishi uchun o'zgaruvchi
  bool _showText = true;

  final List<Color> _colors = [
    Colors.green,
    const Color(0xFF2E7D32), // Dark Green
    Colors.blue,
    Colors.teal,
    Colors.amber,
  ];

  void _startTherapy() {
    setState(() {
      _isStarted = true;
      _secondsLeft = (_duration * 60).toInt();
      _showText = true; // Boshida matn ko'rinadi
    });

    // 2 soniyadan keyin asosiy matnlarni sekin o'chirish
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _isStarted) {
        setState(() {
          _showText = false;
        });
      }
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        _stopTherapy();
      }
    });
  }

  void _stopTherapy() {
    _timer?.cancel();
    setState(() {
      _isStarted = false;
      _showText = true;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ---------------------------------------------------------
    // AKTIV REJIM (Rangli ekran)
    // ---------------------------------------------------------
    if (_isStarted) {
      return Scaffold(
        backgroundColor: _selectedColor,
        body: InkWell(
          onTap: _stopTherapy, // Ekranni bossa chiqib ketadi
          child: Stack(
            children: [
              // 1. O'RTADAGI ASOSIY MATN (2 soniyada yo'qoladi)
              Center(
                child: AnimatedOpacity(
                  opacity: _showText ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 1000), // Sekinroq yo'qoladi
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Chuqur nafas oling va rangga tikiling...",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          "Chiqish uchun ekranni bosing",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 2. TAYMER (Eng pastda, juda xira, doim turadi)
              Positioned(
                bottom: 30, // Pastdan masofa
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    "${_secondsLeft ~/ 60}:${(_secondsLeft % 60).toString().padLeft(2, '0')}",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.15), // JUDA XIRA (15% ko'rinish)
                      fontSize: 60, // Katta
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ---------------------------------------------------------
    // MENU REJIMI (Sozlamalar)
    // ---------------------------------------------------------
    return Scaffold(
      appBar: AppBar(title: const Text("Ranglar Terapiyasi")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              "Ko'z charchog'ini chiqarish uchun yashil yoki o'zingizga yoqimli rangni tanlang va unga bir muddat tikilib turing.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),
            const Text("Rangni tanlang:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // Ranglar ro'yxati
            Wrap(
              spacing: 15,
              children: _colors.map((color) {
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: _selectedColor == color
                            ? Border.all(color: AppColors.primaryBlueDark, width: 3)
                            : null,
                        boxShadow: [
                          if(_selectedColor == color)
                            BoxShadow(color: color.withOpacity(0.4), blurRadius: 10)
                        ]
                    ),
                    child: _selectedColor == color
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 40),

            // Vaqt slayderi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Davomiyligi:", style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                    "${_duration.toInt()} daqiqa",
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue)
                ),
              ],
            ),
            Slider(
              value: _duration,
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: AppColors.primaryBlue,
              label: "${_duration.toInt()} daqiqa",
              onChanged: (val) => setState(() => _duration = val),
            ),

            const Spacer(),

            // Boshlash tugmasi
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _startTherapy,
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 5
                ),
                child: const Text("BOSHLASH", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}