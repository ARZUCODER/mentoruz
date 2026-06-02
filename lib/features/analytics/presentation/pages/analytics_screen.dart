import 'dart:io';
import 'dart:typed_data';
import 'package:app_usage/app_usage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';

class AppUsageItem {
  final String appName;
  final String packageName;
  final double minutes;
  final Uint8List? icon;

  AppUsageItem({
    required this.appName,
    required this.packageName,
    required this.minutes,
    this.icon,
  });

  Map<String, dynamic> toMap() {
    return {
      'appName': appName,
      'packageName': packageName,
      'minutes': minutes,
    };
  }
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<AppUsageItem> _usageData = [];
  bool _isLoading = true;
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) {
      _initUsage();
    } else {
      setState(() => _isLoading = false);
    }
  }

  final Map<String, String> _knownPackages = {
    'com.android.vending': 'Play Market',
    'com.android.chrome': 'Chrome',
    'com.google.android.youtube': 'YouTube',
    'com.google.android.gm': 'Gmail',
    'com.google.android.apps.maps': 'Google Maps',
    'com.google.android.googlequicksearchbox': 'Google',
    'com.sec.android.app.myfiles': 'Fayllarim',
    'com.sec.android.gallery3d': 'Galereya',
    'com.samsung.android.dialer': 'Telefon',
    'com.samsung.android.messaging': 'Xabarlar',
    'com.microsoft.teams': 'Teams',
    'com.linkedin.android': 'LinkedIn',
    'org.telegram.messenger': 'Telegram',
    'com.instagram.android': 'Instagram',
    'com.facebook.katana': 'Facebook',
    'com.whatsapp': 'WhatsApp',
  };

  final List<String> _blackList = [
    'com.google.android.gms',
    'com.android.systemui',
    'android',
    'com.google.android.packageinstaller',
    'com.android.permissioncontroller',
  ];

  Future<void> _initUsage() async {
    try {
      DateTime endDate = DateTime.now();
      DateTime startDate = DateTime(endDate.year, endDate.month, endDate.day);

      List<AppUsageInfo> usageInfoList = await AppUsage().getAppUsage(startDate, endDate);

      if (usageInfoList.isNotEmpty) {
        setState(() => _permissionGranted = true);
      }

      List<AppInfo> installedApps = await InstalledApps.getInstalledApps(true, true);
      Map<String, AppInfo> appMap = {
        for (var app in installedApps) app.packageName!: app
      };

      List<AppUsageItem> processedData = [];

      for (var info in usageInfoList) {
        if (info.usage.inMinutes < 1) continue;

        if (_blackList.contains(info.packageName)) continue;

        if (info.packageName.toLowerCase().contains('launcher') ||
            info.packageName.toLowerCase().contains('home')) {
          continue;
        }

        String appName = info.packageName;
        Uint8List? icon;

        if (appMap.containsKey(info.packageName)) {
          final app = appMap[info.packageName]!;
          if (app.name != null && app.name!.isNotEmpty) {
            appName = app.name!;
          }
          icon = app.icon;
        }

        appName = _fixAppName(appName, info.packageName);

        processedData.add(AppUsageItem(
          appName: appName,
          packageName: info.packageName,
          minutes: info.usage.inMinutes.toDouble(),
          icon: icon,
        ));
      }

      processedData.sort((a, b) => b.minutes.compareTo(a.minutes));

      if (mounted) {
        setState(() {
          _usageData = processedData;
          _isLoading = false;
          if (_usageData.isNotEmpty) _permissionGranted = true;
        });

        _uploadStatsToFirebase(processedData);
      }
    } catch (e) {
      debugPrint("Analytics Error: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _permissionGranted = false;
        });
      }
    }
  }

  String _fixAppName(String currentName, String packageName) {
    if (_knownPackages.containsKey(packageName)) {
      return _knownPackages[packageName]!;
    }

    if (currentName.startsWith("com.") || currentName.contains(".")) {
      List<String> parts = packageName.split('.');
      if (parts.isNotEmpty) {
        String lastPart = parts.last;
        if (lastPart.isNotEmpty) {
          if (lastPart.toLowerCase() == 'android' && parts.length > 1) {
            lastPart = parts[parts.length - 2];
          }
          return lastPart[0].toUpperCase() + lastPart.substring(1);
        }
      }
    }

    return currentName;
  }

  Future<void> _uploadStatsToFirebase(List<AppUsageItem> items) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final topApps = items.take(10).map((e) => e.toMap()).toList();

      double totalMinutes = 0;
      for(var i in items) totalMinutes += i.minutes;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('daily_stats')
          .doc(today)
          .set({
        'apps': topApps,
        'totalMinutes': totalMinutes,
        'lastUpdated': FieldValue.serverTimestamp(),
        'date': today,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Upload Error: $e");
    }
  }

  Future<void> _askPermission() async {
    setState(() => _isLoading = true);
    await _initUsage();
  }

  @override
  Widget build(BuildContext context) {
    if (!Platform.isAndroid) {
      return Scaffold(
        appBar: AppBar(title: const Text("PHONE BREAK")),
        body: const Center(child: Text("Faqat Android qurilmalarda ishlaydi")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("PHONE BREAK")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _usageData.isEmpty && !_permissionGranted
          ? _buildPermissionRequest()
          : _buildContent(),
    );
  }

  Widget _buildPermissionRequest() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.security, size: 80, color: Colors.grey),
            const SizedBox(height: 20),
            const Text(
              "Statistikani ko'rish uchun ruxsat kerak",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Sozlamalardan 'Usage Access' ruxsatini bering.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _askPermission,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: Colors.white),
              child: const Text("RUXSAT BERISH"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final topApps = _usageData.take(5).toList();
    final mostUsed = _usageData.isNotEmpty ? _usageData.first : null;
    final bool isCritical = mostUsed != null && mostUsed.minutes > 120;

    return RefreshIndicator(
      onRefresh: _initUsage,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mostUsed != null)
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: isCritical ? Colors.red.shade50 : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isCritical ? Colors.red.shade200 : Colors.green.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isCritical ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                      color: isCritical ? Colors.red : Colors.green,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isCritical ? "Diqqat! Me'yordan oshib ketdi." : "Barakalla! Me'yorda.",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isCritical ? Colors.red.shade900 : Colors.green.shade900,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isCritical
                                ? "Siz ${mostUsed.appName} ilovasini juda ko'p ishlatyapsiz."
                                : "Bugungi faolligingiz nazorat ostida.",
                            style: TextStyle(
                              color: isCritical ? Colors.red.shade700 : Colors.green.shade700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            const Text(
              "Kunlik Faollik (Top 5)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryBlueDark),
            ),
            const SizedBox(height: 20),

            if (topApps.isNotEmpty)
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: topApps.first.minutes * 1.2,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => Colors.blueGrey,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          return BarTooltipItem(
                            '${topApps[group.x.toInt()].appName}\n',
                            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            children: [
                              TextSpan(
                                text: '${rod.toY.toInt()} daq',
                                style: const TextStyle(color: Colors.yellow),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() < topApps.length) {
                              String name = topApps[value.toInt()].appName;
                              if (name.length > 6) name = "${name.substring(0, 5)}..";
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              );
                            }
                            return const SizedBox();
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    barGroups: topApps.asMap().entries.map((e) {
                      final index = e.key;
                      final item = e.value;
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: item.minutes,
                            color: item.minutes > 120 ? Colors.redAccent : AppColors.primaryBlue,
                            width: 20,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: topApps.first.minutes * 1.2,
                              color: Colors.grey.withOpacity(0.1),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),

            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 10),

            const Text(
              "Barcha ilovalar",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryBlueDark),
            ),
            const SizedBox(height: 10),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _usageData.length,
              itemBuilder: (context, index) {
                final item = _usageData[index];
                final bool isHeavyUsage = item.minutes > 120;

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: item.icon != null
                        ? Image.memory(item.icon!, width: 40, height: 40)
                        : CircleAvatar(
                      backgroundColor: isHeavyUsage ? Colors.red.withOpacity(0.1) : AppColors.primaryBlue.withOpacity(0.1),
                      child: Icon(Icons.apps, color: isHeavyUsage ? Colors.red : AppColors.primaryBlue),
                    ),
                    title: Text(
                      item.appName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: isHeavyUsage
                        ? const Text("Me'yordan ortiq!", style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))
                        : null,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isHeavyUsage ? Colors.red.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "${item.minutes.toInt()} daq",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isHeavyUsage ? Colors.red : AppColors.primaryBlueDark,
                            fontSize: 14),
                      ),
                    ),
                  ),
                );
              },
            )
          ],
        ),
      ),
    );
  }
}