import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static final PreferencesService _instance = PreferencesService._internal();

  factory PreferencesService() => _instance;

  PreferencesService._internal();

  SharedPreferences? _preferences;

  bool get isInitialized => _preferences != null;

  SharedPreferences get prefs {
    final instance = _preferences;
    if (instance == null) {
      throw StateError(
        'PreferencesService has not been initialized. Call init() before accessing prefs.',
      );
    }
    return instance;
  }

  Future<void> init({bool force = false}) async {
    if (force || _preferences == null) {
      _preferences = await SharedPreferences.getInstance();
    }
  }

  bool? getBool(String key) => prefs.getBool(key);
  Future<bool> setBool(String key, bool value) => prefs.setBool(key, value);

  double? getDouble(String key) => prefs.getDouble(key);
  Future<bool> setDouble(String key, double value) =>
      prefs.setDouble(key, value);

  int? getInt(String key) => prefs.getInt(key);
  Future<bool> setInt(String key, int value) => prefs.setInt(key, value);

  String? getString(String key) => prefs.getString(key);
  Future<bool> setString(String key, String value) =>
      prefs.setString(key, value);

  List<String>? getStringList(String key) => prefs.getStringList(key);
  Future<bool> setStringList(String key, List<String> value) =>
      prefs.setStringList(key, value);

  Future<bool> remove(String key) => prefs.remove(key);
}
