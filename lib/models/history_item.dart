// lib/models/history_item.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'classification_result.dart';
import '../utils/app_constants.dart';

class HistoryService {
  static Future<List<ClassificationResult>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getString(AppConstants.prefHistoryJson);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => ClassificationResult.fromJson(e as Map<String,dynamic>)).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(ClassificationResult result) async {
    final prefs   = await SharedPreferences.getInstance();
    final current = await loadAll();
    current.insert(0, result);
    // Batasi riwayat 100 item
    final trimmed = current.take(100).toList();
    await prefs.setString(
      AppConstants.prefHistoryJson,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> deleteById(String id) async {
    final prefs   = await SharedPreferences.getInstance();
    final current = await loadAll();
    current.removeWhere((e) => e.id == id);
    await prefs.setString(
      AppConstants.prefHistoryJson,
      jsonEncode(current.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefHistoryJson);
  }

  static Future<Map<String, int>> getStats() async {
    final all  = await loadAll();
    final map  = <String, int>{'total': all.length, 'aman': 0, 'ringan': 0, 'sedang': 0, 'berat': 0};
    for (final r in all) {
      map[r.damageClass.severity] = (map[r.damageClass.severity] ?? 0) + 1;
    }
    return map;
  }
}