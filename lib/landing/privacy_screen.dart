import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/legal_text.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _isUzbek = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_isUzbek ? "Maxfiylik Siyosati" : "Privacy Policy"),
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
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                _isUzbek ? LegalText.privacyPolicyUz : LegalText.privacyPolicyEn,
                style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }
}