import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _taskService = TaskService();

  List<AppTask> tasks = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadTasks() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      tasks = await _taskService.getTasks();
    } on ApiException catch (e) {
      errorMessage = e.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// يستخرج مهمة من نص حر عبر الـ AI بدون حفظها (للمراجعة قبل الحفظ)
  Future<ExtractedTask?> extractFromText(String text) async {
    try {
      return await _taskService.extractFromText(text);
    } on ApiException catch (e) {
      errorMessage = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<bool> addTask({
    required String title,
    String? date,
    String? time,
    TaskCategory category = TaskCategory.other,
  }) async {
    try {
      final task = await _taskService.createTask(
        title: title,
        date: date,
        time: time,
        category: category,
      );
      tasks = [...tasks, task];
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleDone(AppTask task) async {
    // تحديث متفائل (optimistic update) عشان الواجهة تحس أسرع
    final updated = task.copyWith(isDone: !task.isDone);
    tasks = tasks.map((t) => t.id == task.id ? updated : t).toList();
    notifyListeners();
    try {
      await _taskService.updateTask(task.id, isDone: updated.isDone);
    } on ApiException catch (e) {
      // تراجع لو فشل الطلب
      tasks = tasks.map((t) => t.id == task.id ? task : t).toList();
      errorMessage = e.message;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    final backup = tasks;
    tasks = tasks.where((t) => t.id != id).toList();
    notifyListeners();
    try {
      await _taskService.deleteTask(id);
    } on ApiException catch (e) {
      tasks = backup;
      errorMessage = e.message;
      notifyListeners();
    }
  }
}
