import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/legal_text.dart';

class PairingInfoScreen extends StatefulWidget {
  const PairingInfoScreen({super.key});

  @override
  State<PairingInfoScreen> createState() => _PairingInfoScreenState();
}

class _PairingInfoScreenState extends State<PairingInfoScreen> {
  bool _isUzbek = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_isUzbek ? "QR Kod & Ma'lumotlar" : "QR Code & Data Info"),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ToggleButtons(
              isSelected: [_isUzbek, !_isUzbek],
              onPressed: (int index) {
                setState(() {
                  _isUzbek = index == 0;
                });
              },
              color: Colors.white70,
              selectedColor: AppColors.primaryBlue,
              fillColor: Colors.white,
              borderRadius: BorderRadius.circular(8),
              constraints: const BoxConstraints(minHeight: 30, minWidth: 40),
              children: const [
                Text("UZ", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("EN", style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange.shade50, // Ogohlantirish rangi
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                children: [
                  const Icon(Icons.info_outline, color: Colors.orange, size: 40),
                  const SizedBox(height: 10),
                  Text(
                    _isUzbek ? LegalText.pairingWarningUz : LegalText.pairingWarningEn,
                    style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}