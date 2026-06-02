import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class AiLimitService {
  static final AiLimitService _instance = AiLimitService._internal();
  factory AiLimitService() => _instance;
  AiLimitService._internal();

  Future<bool> canUseAi(int dailyLimit, int monthlyLimit) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final thisMonthStr = DateFormat('yyyy-MM').format(now);

    final lastDate = prefs.getString('ai_last_date') ?? '';
    final lastMonth = prefs.getString('ai_last_month') ?? '';

    if (lastDate != todayStr) {
      await prefs.setInt('ai_daily_count', 0);
      await prefs.setString('ai_last_date', todayStr);
    }

    if (lastMonth != thisMonthStr) {
      await prefs.setInt('ai_monthly_count', 0);
      await prefs.setString('ai_last_month', thisMonthStr);
    }

    final dailyCount = prefs.getInt('ai_daily_count') ?? 0;
    final monthlyCount = prefs.getInt('ai_monthly_count') ?? 0;

    return dailyCount < dailyLimit && monthlyCount < monthlyLimit;
  }

  Future<void> incrementUsage() async {
    final prefs = await SharedPreferences.getInstance();
    final dailyCount = prefs.getInt('ai_daily_count') ?? 0;
    final monthlyCount = prefs.getInt('ai_monthly_count') ?? 0;

    await prefs.setInt('ai_daily_count', dailyCount + 1);
    await prefs.setInt('ai_monthly_count', monthlyCount + 1);
  }
}