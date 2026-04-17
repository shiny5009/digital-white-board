import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CalendarStore {
  Map<String, List<String>> mapEntries = {};
  static const _key = 'calendar_store';
  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final str = _prefs!.getString(_key);
    if (str != null) {
      final data = jsonDecode(str) as Map<String, dynamic>;
      mapEntries = data.map((k, v) => MapEntry(k, List<String>.from(v)));
    }
  }

  Future<void> save() async {
    _prefs ??= await SharedPreferences.getInstance();
    final str = jsonEncode(mapEntries);
    await _prefs!.setString(_key, str);
  }
}
