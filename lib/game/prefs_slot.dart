import 'package:shared_preferences/shared_preferences.dart';

import 'campaign.dart';

class PrefsSlot implements SaveSlot {
  final _prefs = SharedPreferencesAsync();
  static const _key = 'campaign_v2';

  @override
  Future<String?> read() => _prefs.getString(_key);

  @override
  Future<void> write(String data) => _prefs.setString(_key, data);
}
