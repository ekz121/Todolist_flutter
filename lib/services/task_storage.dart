import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

class TaskStorage {
  static const String _storageKey = 'todolist_tasks';

  static Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString(_storageKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map(
          (item) => Task.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  static Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();

    final String data = jsonEncode(
      tasks.map((task) => task.toJson()).toList(),
    );

    final saved = await prefs.setString(
      _storageKey,
      data,
    );

    if (!saved) {
      throw Exception('Gagal menyimpan data tugas.');
    }
  }

  static Future<void> clearTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final removed = await prefs.remove(_storageKey);

    if (!removed) {
      throw Exception('Gagal menghapus data tugas.');
    }
  }
}