import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  SettingsStorage(this._prefs);

  static const _remindersKey = 'daily_reminders';

  final SharedPreferences _prefs;

  bool get remindersEnabled => _prefs.getBool(_remindersKey) ?? true;

  Future<void> setRemindersEnabled(bool value) => _prefs.setBool(_remindersKey, value);
}
