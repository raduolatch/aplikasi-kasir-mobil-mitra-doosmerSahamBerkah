import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyTx = 'ds_transactions';
  static const String _keyUsers = 'ds_users';
  static const String _keySettings = 'ds_settings';
  static const String _keyPrices = 'ds_prices';

  // Transactions
  static Future<List<Map<String, dynamic>>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyTx);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveTransactions(
    List<Map<String, dynamic>> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTx, jsonEncode(data));
  }

  // Users
  static Future<List<Map<String, dynamic>>> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUsers);

    if (raw == null || raw.isEmpty) {
      return [
        {
          'id': 1,
          'username': 'admin',
          'password': 'admin123',
          'nama': 'Administrator',
          'role': 'admin',
          'll': '—',
        },
        {
          'id': 2,
          'username': 'kasir1',
          'password': 'kasir123',
          'nama': 'Siti Rahayu',
          'role': 'kasir',
          'll': '—',
        },
      ];
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveUsers(
    List<Map<String, dynamic>> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsers, jsonEncode(data));
  }

  // Settings
  static Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keySettings);

    if (raw == null || raw.isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! Map) {
        return {};
      }

      return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return {};
    }
  }

  static Future<void> saveSettings(
    Map<String, dynamic> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySettings, jsonEncode(data));
  }

  // Prices
  static Future<Map<String, dynamic>> loadPrices() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyPrices);

    if (raw == null || raw.isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! Map) {
        return {};
      }

      return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return {};
    }
  }

  static Future<void> savePrices(
    Map<String, dynamic> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyPrices,
      jsonEncode(data),
    );
  }

  static Future<void> clearPrices() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPrices);
  }
}