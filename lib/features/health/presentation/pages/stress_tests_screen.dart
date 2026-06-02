import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/datasources/stress_test_data.dart';

class StressTestsScreen extends StatefulWidget {
  const StressTestsScreen({super.key});

  @override
  State<StressTestsScreen> createState() => _StressTestsScreenState();
}

class _StressTestsScreenState extends State<StressTestsScreen> {
  // Qaysi test tanlangan? (null bo'lsa menyu ko'rinadi)
  int? _selectedTestIndex;

  // Test jarayoni
  int _currentQuestionIndex = 0;
  int _totalScore = 0;
  bool _isCompleted = false;

  void _startTest(int index) {
    setState(() {
      _selectedTestIndex = index;
      _currentQuestionIndex = 0;
      _totalScore = 0;
      _isCompleted = false;
    });
  }

  void _answerQuestion(int score) {
    List<StressQuestion> currentQuestions = _getCurrentQuestions();

    setState(() {
      _totalScore += score;
      if (_currentQuestionIndex < currentQuestions.length - 1) {
        _currentQuestionIndex++;
      } else {
        _isCompleted = true;
      }
    });
  }

  List<StressQuestion> _getCurrentQuestions() {
    switch (_selectedTestIndex) {
      case 1: return StressTestData.test1Questions;
      case 2: return StressTestData.test2Questions;
      case 3: return StressTestData.test3Questions;
      default: return [];
    }
  }

  StressTestResult _getResult() {
    List<StressTestResult> results;
    switch (_selectedTestIndex) {
      case 1: results = StressTestData.test1Results; break;
      case 2: results = StressTestData.test2Results; break;
      case 3: results = StressTestData.test3Results; break;
      default: return StressTestData.test1Results[0];
    }

    return results.firstWhere(
          (r) => _totalScore >= r.minScore && _totalScore <= r.maxScore,
      orElse: () => results.last,
    );
  }

  void _reset() {
    setState(() {
      _selectedTestIndex = null;
      _isCompleted = false;
      _totalScore = 0;
      _currentQuestionIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedTestIndex == null ? "Stress Testlari" : "Test $_selectedTestIndex"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_selectedTestIndex != null) {
              _reset();
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: _selectedTestIndex == null ? _buildMenu() : _buildTestBody(),
    );
  }

  // 1. MENU QISMI
  Widget _buildMenu() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildTestCard(
          1,
          "Umumiy Stress Holati",
          "Charchoq va asabiylik darajasini aniqlash.",
          Icons.battery_alert,
          Colors.orange,
        ),
        _buildTestCard(
          2,
          "Kundalik Faollik (NEAT)",
          "Kun davomidagi harakat va charchoq balansi.",
          Icons.directions_walk,
          Colors.green,
        ),
        _buildTestCard(
          3,
          "Talabalar Uchun Stress",
          "Imtihonlar va o'qish bilan bog'liq ruhiy holat.",
          Icons.school,
          Colors.blue,
        ),
      ],
    );
  }

  Widget _buildTestCard(int index, String title, String subtitle, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _startTest(index),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 5),
                    Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  // 2. TEST JARAYONI VA NATIJA
  Widget _buildTestBody() {
    if (_isCompleted) {
      final result = _getResult();
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Natija Iconi
              Icon(
                _totalScore > 15 ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                size: 80,
                color: _totalScore > 15 ? Colors.red : Colors.green,
              ),
              const SizedBox(height: 20),

              const Text("Test Natijasi:", style: TextStyle(fontSize: 18, color: Colors.grey)),
              Text(
                result.title,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primaryBlueDark),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaryBlue.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    const Text("Xulosa va Tavsiya:", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(
                      result.description,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _reset,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("BOSHQA TEST YECHISH"),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final questions = _getCurrentQuestions();
    final question = questions[_currentQuestionIndex];

    return Column(
      children: [
        // Progress Bar
        LinearProgressIndicator(
          value: (_currentQuestionIndex + 1) / questions.length,
          backgroundColor: Colors.grey[200],
          color: AppColors.primaryBlue,
          minHeight: 6,
        ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Savol ${_currentQuestionIndex + 1}/${questions.length}",
                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  question.question,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const Spacer(),

                // Variantlar
                ...question.options.map((option) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: OutlinedButton(
                      onPressed: () => _answerQuestion(option.score),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: BorderSide(color: AppColors.primaryBlue.withOpacity(0.3)),
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                      child: Text(
                        option.text, // FAQAT TEXT KO'RINADI, BALL EMAS
                        style: const TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                    ),
                  ),
                )),
                const Spacer(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}