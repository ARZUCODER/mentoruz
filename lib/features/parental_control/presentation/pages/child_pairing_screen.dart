import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/services/pairing_service.dart';
import '../../../../core/constants/legal_text.dart'; // Legal Text import qilindi

class ChildPairingScreen extends StatefulWidget {
  const ChildPairingScreen({super.key});

  @override
  State<ChildPairingScreen> createState() => _ChildPairingScreenState();
}

class _ChildPairingScreenState extends State<ChildPairingScreen> {
  final PairingService _pairingService = PairingService();
  String? _code;
  bool _isLoading = false;
  bool _isConsentGiven = false; // Rozilik berilganmi?

  // Kod yaratishdan oldin ogohlantirish chiqarish
  Future<void> _showConsentDialog() async {
    // Tilni aniqlash (oddiyroq usulda, contextdan locale olib)
    // Hozircha default UZ, agar xohlasangiz toggle qo'yish mumkin
    bool isUzbek = true;

    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // Tashqarini bosib yopib bo'lmaydi
      builder: (ctx) => StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isUzbek ? "Diqqat! Muhim Ogohlantirish" : "Warning! Important Notice",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                height: 300, // Scroll bo'lishi uchun
                width: double.maxFinite,
                child: Column(
                  children: [
                    // Tilni o'zgartirish (Dialog ichida)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => isUzbek = true),
                          child: Text("UZ", style: TextStyle(fontWeight: FontWeight.bold, color: isUzbek ? AppColors.primaryBlue : Colors.grey)),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => setState(() => isUzbek = false),
                          child: Text("EN", style: TextStyle(fontWeight: FontWeight.bold, color: !isUzbek ? AppColors.primaryBlue : Colors.grey)),
                        ),
                      ],
                    ),
                    const Divider(),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Text(
                          isUzbek ? LegalText.pairingWarningUz : LegalText.pairingWarningEn,
                          style: const TextStyle(fontSize: 14, height: 1.4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(isUzbek ? "Bekor qilish" : "Cancel", style: const TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
                  child: Text(
                      isUzbek ? "ROZIMAN VA DAVOM ETAMAN" : "I AGREE & PROCEED",
                      style: const TextStyle(color: Colors.white, fontSize: 12)
                  ),
                ),
              ],
            );
          }
      ),
    );

    if (result == true) {
      setState(() {
        _isConsentGiven = true;
      });
      _generateCode();
    }
  }

  Future<void> _generateCode() async {
    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final code = await _pairingService.generatePairingCode(user.uid);
      if (mounted) {
        setState(() {
          _code = code;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ulanish")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. Agar hali rozilik berilmagan bo'lsa
              if (!_isConsentGiven) ...[
                const Icon(Icons.security, size: 80, color: AppColors.primaryBlue),
                const SizedBox(height: 20),
                const Text(
                  "Ota-ona nazorati uchun kod olish",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Kodni olish uchun ma'lumotlarni ulashish shartlari bilan tanishib chiqishingiz kerak.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _showConsentDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 5,
                    ),
                    child: const Text("KODNI YARATISH"),
                  ),
                ),
              ]

              // 2. Agar rozilik berilgan va yuklanayotgan bo'lsa
              else if (_isLoading) ...[
                const CircularProgressIndicator(color: AppColors.primaryBlue),
                const SizedBox(height: 20),
                const Text("Maxfiy kod yaratilmoqda..."),
              ]

              // 3. Kod yaratib bo'lingan holat
              else if (_code != null) ...[
                  const Text(
                    "Ota-onangizga ushbu kodni ko'rsating",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        color: Colors.yellow.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange)
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning, size: 16, color: Colors.orange),
                        SizedBox(width: 5),
                        Text("Kodni begonalarga bermang!", style: TextStyle(fontSize: 12, color: Colors.brown)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Kod matni
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primaryBlue),
                    ),
                    child: SelectableText( // Copy qilish mumkin bo'lishi uchun
                      _code!,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 8,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // QR Kod
                  QrImageView(
                    data: _code!,
                    version: QrVersions.auto,
                    size: 200.0,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AppColors.primaryBlue,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppColors.primaryBlue,
                    ),
                  ),

                  const SizedBox(height: 40),
                  ElevatedButton.icon(
                    onPressed: () => context.go('/home'),
                    icon: const Icon(Icons.check),
                    label: const Text("Tugatish"),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white
                    ),
                  )
                ]
            ],
          ),
        ),
      ),
    );
  }
}