import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/notification_service.dart';

class ExerciseTimerScreen extends StatefulWidget {
  final String exerciseId;
  final String title;

  const ExerciseTimerScreen({
    super.key,
    required this.exerciseId,
    required this.title,
  });

  @override
  State<ExerciseTimerScreen> createState() => _ExerciseTimerScreenState();
}

class _ExerciseTimerScreenState extends State<ExerciseTimerScreen> with WidgetsBindingObserver {
  int _seconds = 0;
  Timer? _timer;
  bool _isActive = false;
  bool _isReminderSet = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSavedTime();
    _checkReminderStatus();
  }

  Future<void> _loadSavedTime() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _seconds = prefs.getInt('total_time_${widget.exerciseId}') ?? 0;
    });
  }

  Future<void> _checkReminderStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isReminderSet = prefs.getBool('reminder_${widget.exerciseId}') ?? false;
    });
  }

  Future<void> _toggleReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final service = NotificationService();
    final int notificationId = int.parse(widget.exerciseId);

    if (_isReminderSet) {
      await service.cancelNotification(notificationId);
      await prefs.setBool('reminder_${widget.exerciseId}', false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Eslatma o'chirildi")));
      }
    } else {
      await service.schedulePeriodicNotification(
        id: notificationId,
        title: "Diqqat! Jismoniy faollik",
        body: "Siz bugun ${widget.title} mashqini bajarmadingiz. Jismoniy faollik bo'yicha orqada qolayapsiz!",
      );
      await prefs.setBool('reminder_${widget.exerciseId}', true);
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Eslatma o'rnatildi"),
            content: const Text("Agar mashqni bajarmasangiz, har 1 soatda sizga eslatma yuboramiz."),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tushunarli"))
            ],
          ),
        );
      }
    }

    setState(() {
      _isReminderSet = !_isReminderSet;
    });
  }

  Future<void> _saveTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_time_${widget.exerciseId}', _seconds);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _saveTime();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (_isActive) {
        _stopTimer();
      }
    }
  }

  void _startTimer() {
    if (_isActive) return;
    setState(() => _isActive = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _seconds++);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    setState(() => _isActive = false);
    _saveTime();
  }

  String _formatTime(int totalSeconds) {
    int h = totalSeconds ~/ 3600;
    int m = (totalSeconds % 3600) ~/ 60;
    int s = totalSeconds % 60;
    return "${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: Icon(
              _isReminderSet ? Icons.notifications_active : Icons.notifications_off,
              color: _isReminderSet ? Colors.yellow : Colors.white,
            ),
            onPressed: _toggleReminder,
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                color: _isActive ? AppColors.primaryBlue.withOpacity(0.05) : Colors.grey.shade50,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _isActive ? AppColors.primaryBlue : Colors.grey.shade300,
                  width: 8,
                ),
                boxShadow: _isActive
                    ? [
                  BoxShadow(
                    color: AppColors.primaryBlue.withOpacity(0.2),
                    blurRadius: 30,
                    spreadRadius: 5,
                  )
                ]
                    : [],
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                      Icons.timer,
                      size: 40,
                      color: _isActive ? AppColors.primaryBlue : Colors.grey
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _formatTime(_seconds),
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: _isActive ? AppColors.primaryBlueDark : Colors.black87,
                      fontFamily: "monospace",
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text("Umumiy vaqt", style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),

            const SizedBox(height: 40),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _isActive ? _stopTimer : _startTimer,
                  icon: Icon(_isActive ? Icons.pause : Icons.play_arrow),
                  label: Text(
                    _isActive ? "TO'XTATISH" : "BOSHLASH",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isActive ? Colors.orange : AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 5,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextButton.icon(
              onPressed: _toggleReminder,
              icon: Icon(Icons.alarm_add, color: _isReminderSet ? Colors.red : AppColors.primaryBlue),
              label: Text(
                _isReminderSet ? "Eslatmani o'chirish" : "Eslatma belgilash",
                style: TextStyle(
                    color: _isReminderSet ? Colors.red : AppColors.primaryBlue,
                    fontWeight: FontWeight.bold
                ),
              ),
            ),

            const SizedBox(height: 20),
            if (!_isActive && _seconds > 0)
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Natija avtomatik saqlandi")));
                  Navigator.pop(context);
                },
                child: const Text("Chiqish va Saqlash", style: TextStyle(fontSize: 16)),
              ),
          ],
        ),
      ),
    );
  }
}