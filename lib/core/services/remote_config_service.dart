import 'package:firebase_remote_config/firebase_remote_config.dart';

class RemoteConfigService {
  static final RemoteConfigService _instance = RemoteConfigService._internal();
  factory RemoteConfigService() => _instance;
  RemoteConfigService._internal();

  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;

  Future<void> init() async {
    await _remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(minutes: 1),
      minimumFetchInterval: const Duration(hours: 1),
    ));

    await _remoteConfig.setDefaults(const {
      'gemini_api_key': '',
      'ai_daily_limit': 5,
      'ai_monthly_limit': 30,
    });

    await _remoteConfig.fetchAndActivate();
  }

  String get geminiApiKey => _remoteConfig.getString('gemini_api_key');
  int get aiDailyLimit => _remoteConfig.getInt('ai_daily_limit');
  int get aiMonthlyLimit => _remoteConfig.getInt('ai_monthly_limit');
}