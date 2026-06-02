import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class EveningWalkScreen extends StatefulWidget {
  const EveningWalkScreen({super.key});

  @override
  State<EveningWalkScreen> createState() => _EveningWalkScreenState();
}

class _EveningWalkScreenState extends State<EveningWalkScreen> with WidgetsBindingObserver {
  int _seconds = 0;
  Timer? _timer;
  bool _isActive = false;
  final List<String> _history = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (_isActive) {
        setState(() => _isActive = false);
        _timer?.cancel();
      }
    }
  }

  void _toggleTimer() {
    if (_isActive) {
      _timer?.cancel();
      if (_seconds > 30) {
        final now = DateTime.now();
        final timeStr = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
        _history.insert(0, "$timeStr - ${(_seconds/60).toStringAsFixed(1)} daqiqa");
      }
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _seconds++);
      });
    }
    setState(() => _isActive = !_isActive);
  }

  String _formatTime(int seconds) {
    int h = seconds ~/ 3600;
    int m = (seconds % 3600) ~/ 60;
    int s = seconds % 60;
    return "${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kechki Sayr")),
      body: Column(
        children: [
          const SizedBox(height: 50),
          Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
                color: _isActive ? AppColors.primaryBlue.withOpacity(0.1) : Colors.grey.shade100,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryBlue, width: 5),
                boxShadow: [
                  if (_isActive) BoxShadow(color: AppColors.primaryBlue.withOpacity(0.3), blurRadius: 20)
                ]
            ),
            alignment: Alignment.center,
            child: Text(
              _formatTime(_seconds),
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.primaryBlueDark),
            ),
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: _toggleTimer,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isActive ? Colors.orange : AppColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: Text(_isActive ? "TO'XTATISH" : "SAYRNI BOSHLASH", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 30),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text("Sayrlar Tarixi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _history.length,
              itemBuilder: (context, index) => ListTile(
                leading: const Icon(Icons.directions_walk, color: AppColors.primaryBlue),
                title: Text(_history[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}