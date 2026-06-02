import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';

class ChildMonitorScreen extends StatelessWidget {
  final String childId;
  final String childName;

  const ChildMonitorScreen({super.key, required this.childId, required this.childName});

  @override
  Widget build(BuildContext context) {
    final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: Text("$childName faolligi")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(childId)
            .collection('daily_stats')
            .doc(today)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.phonelink_erase, size: 80, color: Colors.grey),
                  const SizedBox(height: 20),
                  Text("$childName bugun telefon ishlatmadi.", style: const TextStyle(fontSize: 16)),
                ],
              ),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final double totalMinutes = (data['totalMinutes'] ?? 0).toDouble();
          final List<dynamic> rawApps = data['apps'] ?? [];

          // Ilovalarni Listga o'tkazish
          List<Map<String, dynamic>> apps = List<Map<String, dynamic>>.from(rawApps);

          // Data bo'lsa ko'rsatamiz
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Umumiy vaqt kartasi
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.primaryBlue, AppColors.primaryBlueDark]),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: AppColors.primaryBlue.withOpacity(0.3), blurRadius: 10)],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Jami vaqt", style: TextStyle(color: Colors.white70)),
                          SizedBox(height: 5),
                          Text("Bugun", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Text(
                        _formatTime(totalMinutes),
                        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
                const Text("Eng ko'p ishlatilgan ilovalar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                // Grafik (Pie Chart)
                if (apps.isNotEmpty)
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: _generateChartData(apps),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                // Ilovalar ro'yxati
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: apps.length,
                  itemBuilder: (context, index) {
                    final app = apps[index];
                    final double mins = (app['minutes'] ?? 0).toDouble();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 1,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                          child: Text((index + 1).toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                        ),
                        title: Text(app['appName'] ?? "Noma'lum", style: const TextStyle(fontWeight: FontWeight.bold)),
                        trailing: Text(_formatTime(mins), style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatTime(double minutes) {
    int h = minutes ~/ 60;
    int m = (minutes % 60).toInt();
    if (h > 0) return "${h}s ${m}m";
    return "${m}m";
  }

  List<PieChartSectionData> _generateChartData(List<Map<String, dynamic>> apps) {
    // Top 5 talikni olib grafik chizamiz
    final topApps = apps.take(5).toList();
    final List<Color> colors = [Colors.blue, Colors.red, Colors.orange, Colors.green, Colors.purple];

    return List.generate(topApps.length, (i) {
      final app = topApps[i];
      final double value = (app['minutes'] ?? 0).toDouble();
      return PieChartSectionData(
        color: colors[i % colors.length],
        value: value,
        title: '',
        radius: 50,
      );
    });
  }
}