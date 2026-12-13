import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

/// Guarda datos locales con shared_preferences:
/// favoritos, filtro seleccionado y tareas creadas en el formulario.
class StorageService {
  static const String _favoritesKey = 'favorite_ids';
  static const String _filterKey = 'task_filter';
  static const String _localTasksKey = 'local_tasks';

  Future<Set<int>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_favoritesKey) ?? [];
    return ids.map(int.tryParse).nonNulls.toSet();
  }

  Future<void> saveFavorites(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _favoritesKey,
      ids.map((id) => id.toString()).toList(),
    );
  }

  Future<String?> loadFilter() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_filterKey);
  }

  Future<void> saveFilter(String filterName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_filterKey, filterName);
  }

  /// Si el texto guardado está dañado, devuelve una lista vacía para que la
  /// app pueda seguir cargando las tareas de la API.
  Future<List<Task>> loadLocalTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_localTasksKey);
    if (raw == null) return [];

    try {
      final data = jsonDecode(raw) as List<dynamic>;
      return data
          .map((item) => Task.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Las tareas guardadas están dañadas: $e');
      return [];
    }
  }

  Future<void> saveLocalTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await prefs.setString(_localTasksKey, raw);
  }
}
