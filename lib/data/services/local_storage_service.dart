import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persistence contract for saving and loading the application snapshot.
abstract class StorageService {
  Future<Map<String, dynamic>?> readJson(String key);
  Future<void> writeJson(String key, Map<String, dynamic> data);
  Future<void> remove(String key);
}

/// Device-backed persistence using [SharedPreferences].
class SharedPreferencesStorageService implements StorageService {
  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
  }

  @override
  Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}

/// Fast volatile storage implementation for unit and widget tests.
class InMemoryStorageService implements StorageService {
  final Map<String, String> _store = <String, String>{};

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final raw = _store[key];
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return null;
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> data) async {
    _store[key] = jsonEncode(data);
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }
}
