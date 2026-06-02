import 'dart:convert';
import 'dart:io';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/ilm_ai_gateway.dart';

class FoodItem {
  final String name;
  final int calories;
  final int healthScore;
  final String analysis;
  final String recommendation;
  final String mealType;
  final String dateTime;
  final String imagePath;

  FoodItem({
    required this.name,
    required this.calories,
    required this.healthScore,
    required this.analysis,
    required this.recommendation,
    required this.mealType,
    required this.dateTime,
    required this.imagePath,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'calories': calories,
    'healthScore': healthScore,
    'analysis': analysis,
    'recommendation': recommendation,
    'mealType': mealType,
    'dateTime': dateTime,
    'imagePath': imagePath,
  };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
    name: json['name'],
    calories: json['calories'],
    healthScore: json['healthScore'],
    analysis: json['analysis'],
    recommendation: json['recommendation'],
    mealType: json['mealType'],
    dateTime: json['dateTime'],
    imagePath: json['imagePath'],
  );
}

class EcoFoodScreen extends StatefulWidget {
  const EcoFoodScreen({super.key});

  @override
  State<EcoFoodScreen> createState() => _EcoFoodScreenState();
}

class _EcoFoodScreenState extends State<EcoFoodScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _image;
  bool _isAnalyzing = false;
  int _dailyCalories = 0;
  List<FoodItem> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showDisclaimer());
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? savedList = prefs.getStringList('food_history');
    if (savedList != null) {
      setState(() {
        _history = savedList.map((e) => FoodItem.fromJson(jsonDecode(e))).toList();
        _calculateDailyCalories();
      });
    }
  }

  void _calculateDailyCalories() {
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    int total = 0;
    for (var item in _history) {
      if (item.dateTime.startsWith(todayStr)) {
        total += item.calories;
      }
    }
    setState(() => _dailyCalories = total);
  }

  Future<void> _saveToHistory(FoodItem item) async {
    setState(() {
      _history.insert(0, item);
      _dailyCalories += item.calories;
    });
    _updatePrefs();
  }

  Future<void> _deleteItem(int index) async {
    setState(() {
      FoodItem removed = _history.removeAt(index);
      final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      if (removed.dateTime.startsWith(todayStr)) {
        _dailyCalories -= removed.calories;
      }
    });
    _updatePrefs();
  }

  Future<void> _updatePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> encodedData = _history.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('food_history', encodedData);
  }

  void _showDisclaimer() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('seen_disclaimer') == true) return;
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Muhim Eslatma"),
        content: const Text(
          "AI tahlili faqat tavsiyaviy. Maqsad - sog'lom turmush tarzi.",
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              prefs.setBool('seen_disclaimer', true);
              Navigator.pop(context);
            },
            child: const Text("Tushunarli"),
          )
        ],
      ),
    );
  }

  String _getMealType() {
    int hour = DateTime.now().hour;
    if (hour >= 5 && hour < 11) return "Nonushta";
    if (hour >= 11 && hour < 17) return "Tushlik";
    if (hour >= 17 && hour < 23) return "Kechki ovqat";
    return "Tamaddi";
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 50,
        requestFullMetadata: false,
      );

      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
        _analyzeImage();
      }
    } catch (e) {
      _showError("Rasm tanlashda xatolik: $e");
    }
  }

  Future<void> _analyzeImage() async {
    if (_image == null || _model == null) {
      if (_model == null) _showError("API kaliti topilmadi");
      return;
    }

    setState(() => _isAnalyzing = true);

    final dailyLimit = RemoteConfigService().aiDailyLimit;
    final monthlyLimit = RemoteConfigService().aiMonthlyLimit;
    final canUse = await AiLimitService().canUseAi(dailyLimit, monthlyLimit);

    if (!canUse) {
      _showError("Internet tarmog'ida xatolik yuz berdi. Iltimos, keyinroq qayta urinib ko'ring.");
      setState(() => _isAnalyzing = false);
      return;
    }

    try {
      final imageBytes = await _image!.readAsBytes();
      final prompt = TextPart("""
        Sen professional diyetologsan. Rasmdagi taomni tahlil qil.
        Javobni faqat va faqat quyidagi formatda ber:
        NOMI: [Taom nomi]
        KALORIYA: [Faqat raqam]
        BAHO: [1-10]
        XULOSA: [Sog'lomlik haqida 1-2 gap]
        TAVSIYA: [Qisqa maslahat]
        Agar ovqat bo'lmasa: "XATO: Ovqat emas"
      """);

      final content = [Content.multi([prompt, DataPart('image/jpeg', imageBytes)])];
      final response = await _model!.generateContent(content);
      final text = response.text;

      if (text != null && text.contains("XATO:")) {
        _showError("Rasmda taom aniqlanmadi.");
      } else if (text != null) {
        await AiLimitService().incrementUsage();
        _parseAndSaveResult(text);
      }
    } catch (e) {
      _showError("Tahlil qilishda xatolik. Internetni tekshiring.");
    } finally {
      setState(() => _isAnalyzing = false);
    }
  }

  void _parseAndSaveResult(String text) {
    try {
      String name = "Taom";
      int calories = 0;
      int score = 5;
      String analysis = "";
      String recommendation = "";

      final lines = text.split('\n');
      for (var line in lines) {
        if (line.startsWith("NOMI:")) name = line.replaceAll("NOMI:", "").trim();
        if (line.startsWith("KALORIYA:")) calories = int.tryParse(line.replaceAll("KALORIYA:", "").trim()) ?? 0;
        if (line.startsWith("BAHO:")) score = int.tryParse(line.replaceAll("BAHO:", "").trim()) ?? 5;
        if (line.startsWith("XULOSA:")) analysis = line.replaceAll("XULOSA:", "").trim();
        if (line.startsWith("TAVSIYA:")) recommendation = line.replaceAll("TAVSIYA:", "").trim();
      }

      final newItem = FoodItem(
        name: name,
        calories: calories,
        healthScore: score,
        analysis: analysis,
        recommendation: recommendation,
        mealType: _getMealType(),
        dateTime: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
        imagePath: _image!.path,
      );

      _saveToHistory(newItem);
    } catch (e) {
      _showError("Ma'lumotlarni o'qishda xatolik.");
    }
  }

  void _showError(String msg) {
    if(!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _openAnalytics() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcoFoodAnalyticsScreen(history: _history)),
    );
  }

  void _openDetail(FoodItem item, int index) async {
    final bool? deleted = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FoodDetailScreen(item: item)),
    );

    if (deleted == true) {
      _deleteItem(index);
    }
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
        context: context,
        builder: (_) => SafeArea(
          child: Wrap(
            children: [
              ListTile(
                  leading: const Icon(Icons.photo),
                  title: const Text('Galereya'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  }
              ),
              ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Kamera'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  }
              ),
            ],
          ),
        )
    );
  }

  @override
  Widget build(BuildContext context) {
    final String dateStr = DateFormat('EEEE, d MMMM', 'uz').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text("EcoFood AI"),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights),
            tooltip: "Analitika",
            onPressed: _openAnalytics,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                dateStr.toUpperCase(),
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                    letterSpacing: 1.2
                ),
              ),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primaryBlue, AppColors.primaryBlueDark]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppColors.primaryBlue.withValues(alpha: 0.3), blurRadius: 10)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Bugungi Kaloriya", style: TextStyle(color: Colors.white70, fontSize: 14)),
                      SizedBox(height: 5),
                      Text("Jami iste'mol", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Text(
                      "$_dailyCalories kkal",
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            GestureDetector(
              onTap: _isAnalyzing ? null : () => _showPicker(context),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3), width: 2),
                  image: _image != null ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover) : null,
                ),
                child: _isAnalyzing
                    ? const Center(child: CircularProgressIndicator())
                    : _image == null
                    ? const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo, size: 50, color: AppColors.primaryBlue),
                    Text("Taomni rasmga oling", style: TextStyle(color: Colors.grey)),
                  ],
                )
                    : null,
              ),
            ),

            const SizedBox(height: 30),
            const Align(alignment: Alignment.centerLeft, child: Text("Tarix", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            const SizedBox(height: 10),

            if (_history.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text("Hozircha tarix bo'sh.", style: TextStyle(color: Colors.grey)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _history.length,
                itemBuilder: (context, index) {
                  final item = _history[index];
                  final Color scoreColor = item.healthScore >= 7 ? Colors.green : (item.healthScore >= 4 ? Colors.orange : Colors.red);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 15),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () => _openDetail(item, index),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  image: File(item.imagePath).existsSync()
                                      ? DecorationImage(image: FileImage(File(item.imagePath)), fit: BoxFit.cover)
                                      : null,
                                  color: Colors.grey.shade200
                              ),
                              child: !File(item.imagePath).existsSync() ? const Icon(Icons.broken_image) : null,
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  Text("${item.mealType} • ${item.dateTime.split(' ')[1]}", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text("${item.calories} kkal", style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                                const SizedBox(height: 5),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(color: scoreColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(5)),
                                  child: Text("Baho: ${item.healthScore}", style: TextStyle(color: scoreColor, fontSize: 11, fontWeight: FontWeight.bold)),
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class EcoFoodAnalyticsScreen extends StatelessWidget {
  final List<FoodItem> history;

  const EcoFoodAnalyticsScreen({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    List<BarChartGroupData> barGroups = [];
    double maxCal = 0;

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(date);

      double dayCalories = 0;
      for (var item in history) {
        if (item.dateTime.startsWith(dateStr)) {
          dayCalories += item.calories;
        }
      }

      if (dayCalories > maxCal) maxCal = dayCalories;

      barGroups.add(
        BarChartGroupData(
          x: 6 - i,
          barRods: [
            BarChartRodData(
              toY: dayCalories,
              color: i == 0 ? AppColors.primaryBlue : Colors.grey.shade400,
              width: 16,
              borderRadius: BorderRadius.circular(4),
              backDrawRodData: BackgroundBarChartRodData(
                  show: true, toY: maxCal * 1.2, color: Colors.grey.shade100
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Haftalik Analitika")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text("So'nggi 7 kunlik kaloriya", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            AspectRatio(
              aspectRatio: 1.5,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxCal * 1.2,
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final date = now.subtract(Duration(days: 6 - value.toInt()));
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              DateFormat('E', 'uz').format(date),
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  barGroups: barGroups,
                ),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue),
                  SizedBox(width: 10),
                  Expanded(child: Text("Grafikda har bir ustun bir kunlik umumiy kaloriya miqdorini ko'rsatadi.")),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class FoodDetailScreen extends StatelessWidget {
  final FoodItem item;

  const FoodDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(item.name, style: const TextStyle(color: Colors.white, shadows: [Shadow(color: Colors.black, blurRadius: 10)])),
              background: File(item.imagePath).existsSync()
                  ? Image.file(File(item.imagePath), fit: BoxFit.cover)
                  : Container(color: Colors.grey),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(label: Text(item.mealType), backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1)),
                      Text("${item.calories} kkal", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  _detailCard("Sog'lomlik Darajasi", "${item.healthScore}/10", Icons.health_and_safety,
                      item.healthScore >= 7 ? Colors.green : Colors.orange),

                  _detailCard("AI Xulosasi", item.analysis, Icons.analytics, Colors.black87),
                  _detailCard("Tavsiya", item.recommendation, Icons.tips_and_updates, Colors.blueGrey),

                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text("O'chirish"),
                              content: const Text("Bu ma'lumotni tarix va statistikadan o'chirmoqchimisiz?"),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Yo'q")),
                                TextButton(onPressed: () {
                                  Navigator.pop(ctx);
                                  Navigator.pop(context, true);
                                }, child: const Text("Ha, O'chirish", style: TextStyle(color: Colors.red))),
                              ],
                            )
                        );
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade50, foregroundColor: Colors.red, elevation: 0),
                      icon: const Icon(Icons.delete),
                      label: const Text("Tarixdan O'chirish"),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _detailCard(String title, String content, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(fontSize: 16, height: 1.4)),
        ],
      ),
    );
  }
}