import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class StorageService {
  static const String _tasksKey = 'tasks_v1';
  static const String _draftKey = 'task_draft_v1';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  Future<void> saveTasks(List<Task> tasks) async {
    final List<Map<String, dynamic>> jsonList =
        tasks.map((t) => t.toJson()).toList();
    await _prefs.setString(_tasksKey, jsonEncode(jsonList));
  }

  List<Task> loadTasks() {
    final String? tasksJson = _prefs.getString(_tasksKey);
    if (tasksJson == null) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(tasksJson);
      return jsonList.map((json) => Task.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveDraft(Map<String, dynamic> draft) async {
    await _prefs.setString(_draftKey, jsonEncode(draft));
  }

  Map<String, dynamic>? loadDraft() {
    final String? draftStr = _prefs.getString(_draftKey);
    if (draftStr == null) return null;
    try {
      return jsonDecode(draftStr) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  Future<void> clearDraft() async {
    await _prefs.remove(_draftKey);
  }
}
