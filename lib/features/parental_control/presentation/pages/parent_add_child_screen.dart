import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/services/pairing_service.dart';

class ParentAddChildScreen extends StatefulWidget {
  const ParentAddChildScreen({super.key});

  @override
  State<ParentAddChildScreen> createState() => _ParentAddChildScreenState();
}

class _ParentAddChildScreenState extends State<ParentAddChildScreen> {
  final TextEditingController _codeController = TextEditingController();
  final PairingService _pairingService = PairingService();
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _isLoading = false;

  @override
  void dispose() {
    _scannerController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _connectChild(String code) async {
    if (code.isEmpty) return;

    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final success = await _pairingService.linkChildToParent(user.uid, code);

      if (mounted) {
        setState(() => _isLoading = false);
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Muvaffaqiyatli ulandi!"), backgroundColor: Colors.green),
          );
          context.pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Kod xato yoki eskirgan"), backgroundColor: AppColors.error),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Farzand Qo'shish")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "QR Kodni Skanerlang yoki Kodni kiriting",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            Container(
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primaryBlue, width: 3),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: MobileScanner(
                  controller: _scannerController,
                  onDetect: (capture) {
                    final List<Barcode> barcodes = capture.barcodes;
                    for (final barcode in barcodes) {
                      if (barcode.rawValue != null) {
                        setState(() {
                          _codeController.text = barcode.rawValue!;
                        });
                      }
                    }
                  },
                ),
              ),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: _codeController,
              decoration: InputDecoration(
                labelText: "Kodni kiriting (6 xonali)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () => _connectChild(_codeController.text.toUpperCase()),
                ),
              ),
              style: const TextStyle(fontSize: 24, letterSpacing: 2),
              textCapitalization: TextCapitalization.characters,
            ),

            const SizedBox(height: 20),
            if (_isLoading)
              const CircularProgressIndicator(color: AppColors.primaryBlue),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _connectChild(_codeController.text.toUpperCase()),
                child: const Text("BOG'LASH"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}