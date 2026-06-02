import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DemoDeviceWrapper extends StatefulWidget {
  final Widget child;
  const DemoDeviceWrapper({super.key, required this.child});

  @override
  State<DemoDeviceWrapper> createState() => _DemoDeviceWrapperState();
}

class _DemoDeviceWrapperState extends State<DemoDeviceWrapper> {
  // Default holatda PC versiya (to'liq ekran)
  bool _isPhoneMode = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. ASOSIY EKRAN (CONTENT)
        // Agar Phone mode bo'lsa, markazga kichkina qilib chiqaradi
        // Agar PC mode bo'lsa, to'liq ekranni egallaydi
        Container(
          color: Colors.grey[200], // Orqa fon (faqat phone modeda ko'rinadi)
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              // Phone o'lchamlari (iPhone o'lchamiga yaqin) yoki Full Screen
              width: _isPhoneMode ? 375 : MediaQuery.of(context).size.width,
              height: _isPhoneMode ? 812 : MediaQuery.of(context).size.height,
              decoration: BoxDecoration(
                color: Colors.white,
                // Phone mode bo'lsa, telefon ramkasini chizamiz
                borderRadius: _isPhoneMode ? BorderRadius.circular(30) : null,
                border: _isPhoneMode
                    ? Border.all(color: Colors.black, width: 8)
                    : null,
                boxShadow: _isPhoneMode
                    ? [const BoxShadow(color: Colors.black26, blurRadius: 30, spreadRadius: 5)]
                    : null,
              ),
              child: ClipRRect(
                // Burchaklarni qirqish (faqat phone modeda)
                borderRadius: _isPhoneMode ? BorderRadius.circular(22) : BorderRadius.zero,
                child: widget.child,
              ),
            ),
          ),
        ),

        // 2. BOSHQARUV TUGMALARI (O'ng burchakda)
        Positioned(
          bottom: 30,
          right: 30,
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Telefon tugmasi
                _buildModeBtn(
                  icon: Icons.phone_iphone,
                  label: "Telefon",
                  isActive: _isPhoneMode,
                  onTap: () => setState(() => _isPhoneMode = true),
                ),
                const SizedBox(width: 5),
                // PC tugmasi
                _buildModeBtn(
                  icon: Icons.monitor,
                  label: "Kompyuter",
                  isActive: !_isPhoneMode,
                  onTap: () => setState(() => _isPhoneMode = false),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModeBtn({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: isActive ? Colors.white : Colors.grey),
            if (isActive) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}