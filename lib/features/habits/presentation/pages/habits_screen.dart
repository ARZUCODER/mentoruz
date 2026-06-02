import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  // Default odatlar ro'yxati
  final List<String> _habits = [
    "Erta turish (06:00)",
    "1 stakan suv ichish",
    "Kitob o'qish (20 bet)",
    "Sport bilan shug'ullanish",
    "Yangi narsa o'rganish",
    "Kunlik reja tuzish",
    "Vaqtni to'g'ri taqsimlash",
    "Ota-onaga qo'ng'iroq qilish",
    "Uyqudan oldin telefon ishlatmaslik"
  ];

  Map<String, bool> _habitStatus = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHabits();
  }

  // Xotiradan yuklash
  Future<void> _loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      for (var habit in _habits) {
        _habitStatus[habit] = prefs.getBool(habit) ?? false;
      }
      _isLoading = false;
    });
  }

  // O'zgarishni saqlash
  Future<void> _toggleHabit(String habit, bool? value) async {
    if (value == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(habit, value);

    setState(() {
      _habitStatus[habit] = value;
    });
  }

  // Progressni hisoblash
  double _calculateProgress() {
    if (_habits.isEmpty) return 0.0;
    int completed = _habitStatus.values.where((e) => e).length;
    return completed / _habits.length;
  }

  @override
  Widget build(BuildContext context) {
    double progress = _calculateProgress();

    return Scaffold(
      appBar: AppBar(title: const Text("Kunlik Reja & Liderlik")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : Column(
        children: [
          // Progress Card
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryBlue, AppColors.primaryBlueDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: Column(
              children: [
                const Text(
                  "Bugungi Natijangiz",
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  color: Colors.white,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 10),
                Text(
                  "${(progress * 100).toInt()}% Bajarildi",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Vazifalar Ro'yxati",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryBlueDark),
              ),
            ),
          ),

          // Habits List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _habits.length,
              itemBuilder: (context, index) {
                final habit = _habits[index];
                final isCompleted = _habitStatus[habit] ?? false;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      )
                    ],
                    border: isCompleted
                        ? Border.all(color: AppColors.primaryBlue.withOpacity(0.5))
                        : null,
                  ),
                  child: CheckboxListTile(
                    activeColor: AppColors.primaryBlue,
                    checkColor: Colors.white,
                    title: Text(
                      habit,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                        color: isCompleted ? Colors.grey : Colors.black87,
                      ),
                    ),
                    value: isCompleted,
                    onChanged: (val) => _toggleHabit(habit, val),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}