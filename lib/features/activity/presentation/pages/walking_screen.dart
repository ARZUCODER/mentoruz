import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class WalkingScreen extends StatefulWidget {
  const WalkingScreen({super.key});

  @override
  State<WalkingScreen> createState() => _WalkingScreenState();
}

class _WalkingScreenState extends State<WalkingScreen> {
  int _steps = 2500;
  final int _goal = 10000;

  @override
  Widget build(BuildContext context) {
    double progress = _steps / _goal;

    return Scaffold(
      appBar: AppBar(title: const Text("Kechki Sayr")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 250,
                  height: 250,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 20,
                    backgroundColor: Colors.grey.shade200,
                    color: AppColors.primaryBlue,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.directions_walk, size: 50, color: AppColors.primaryBlue),
                    Text(
                      "$_steps",
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                    ),
                    const Text("Qadam", style: TextStyle(fontSize: 16, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
                ],
              ),
              child: Column(
                children: [
                  Text("Maqsad: $_goal", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text("${(_steps * 0.0007).toStringAsFixed(2)} km", style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() => _steps += 500);
              },
              child: const Text("Simulyatsiya (+500)"),
            )
          ],
        ),
      ),
    );
  }
}