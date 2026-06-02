import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/datasources/exercise_data.dart';

class ExercisesListScreen extends StatefulWidget {
  const ExercisesListScreen({super.key});

  @override
  State<ExercisesListScreen> createState() => _ExercisesListScreenState();
}

class _ExercisesListScreenState extends State<ExercisesListScreen> {
  String? _selectedExerciseId;

  @override
  void initState() {
    super.initState();
    _checkWeeklyResetAndLoad();
  }

  Future<void> _checkWeeklyResetAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();

    final lastResetStr = prefs.getString('last_reset_date');
    DateTime? lastResetDate = lastResetStr != null ? DateTime.parse(lastResetStr) : null;

    if (now.weekday == DateTime.monday) {
      bool needsReset = true;
      if (lastResetDate != null) {
        if (lastResetDate.year == now.year && lastResetDate.month == now.month && lastResetDate.day == now.day) {
          needsReset = false;
        }
      }

      if (needsReset) {
        await prefs.remove('selected_exercise_id');
        await prefs.setString('last_reset_date', now.toIso8601String());
        setState(() {
          _selectedExerciseId = null;
        });
        return;
      }
    }

    final savedId = prefs.getString('selected_exercise_id');
    setState(() {
      _selectedExerciseId = savedId;
    });
  }

  Future<void> _selectExercise(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_exercise_id', id);
    setState(() {
      _selectedExerciseId = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("7 Kun + 7 Odat"),
        actions: [
          IconButton(
            icon: const Icon(Icons.leaderboard),
            onPressed: () => context.push('/leaderboard'),
          )
        ],
      ),
      body: Column(
        children: [
          if (_selectedExerciseId != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.orange.withOpacity(0.1),
              child: Row(
                children: [
                  const Icon(Icons.lock_clock, color: Colors.orange),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Siz ushbu hafta uchun mashq tanlagansiz. Dushanba kuni o'zgaradi.",
                      style: TextStyle(color: Colors.orange[800], fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ExerciseData.exercises.length,
              itemBuilder: (context, index) {
                final item = ExerciseData.exercises[index];
                final isSelected = _selectedExerciseId == item['id'];
                final isLocked = _selectedExerciseId != null && !isSelected;

                return Opacity(
                  opacity: isLocked ? 0.5 : 1.0,
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: isSelected ? 4 : 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: isSelected ? const BorderSide(color: AppColors.primaryBlue, width: 2) : BorderSide.none,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (item['color'] as Color).withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(item['icon'], color: item['color']),
                      ),
                      title: Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      trailing: isLocked
                          ? const Icon(Icons.lock, color: Colors.grey)
                          : const Icon(Icons.play_circle_fill, size: 40, color: AppColors.primaryBlue),
                      onTap: isLocked
                          ? null
                          : () async {
                        if (_selectedExerciseId == null) {
                          await _showConfirmationDialog(item['id'], item['title']);
                        } else {
                          context.push('/exercise-timer', extra: item);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showConfirmationDialog(String id, String title) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Diqqat"),
        content: Text("Siz '$title' mashqini tanlamoqchisiz. Hafta davomida faqat shu mashqni bajara olasiz. Tasdiqlaysizmi?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Yo'q")),
          ElevatedButton(
            onPressed: () {
              _selectExercise(id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: Colors.white),
            child: const Text("Ha, Boshlash"),
          ),
        ],
      ),
    );
  }
}