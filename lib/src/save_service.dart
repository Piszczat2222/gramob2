import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'game_state.dart';

class SaveService {
  SaveService(this._preferences);

  static const _saveKey = 'fusion_stack_save_v1';

  final SharedPreferences _preferences;

  Future<GameState> load() async {
    final rawSave = _preferences.getString(_saveKey);
    if (rawSave == null) {
      return GameState();
    }

    try {
      final decoded = jsonDecode(rawSave);
      if (decoded is Map<String, Object?>) {
        return GameState.fromJson(decoded);
      }
      if (decoded is Map) {
        return GameState.fromJson(Map<String, Object?>.from(decoded));
      }
    } on FormatException {
      await clear();
    }

    return GameState();
  }

  Future<void> save(GameState state) {
    return _preferences.setString(_saveKey, jsonEncode(state.toJson()));
  }

  Future<void> clear() {
    return _preferences.remove(_saveKey);
  }
}
