import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/task.dart';

class TaskService {
  final _api = ApiClient.instance;

  /// GET /tasks -> { tasks: [...] }
  Future<List<AppTask>> getTasks() async {
    final res = await _api.get(ApiConstants.tasks);
    final list = res['tasks'] as List<dynamic>? ?? [];
    return list
        .map((t) => AppTask.fromJson(t as Map<String, dynamic>))
        .toList();
  }

  /// POST /tasks/from-text -> { task: {title, date, time, category} }
  /// ملاحظة: هاد ما بيحفظ المهمة، لازم تستدعي createTask بعدين بالبيانات المستخرجة (بعد ما المستخدم يراجعها)
  Future<ExtractedTask> extractFromText(String text) async {
    final res = await _api.post(ApiConstants.taskFromText, data: {'text': text});
    return ExtractedTask.fromJson(res['task'] as Map<String, dynamic>);
  }

  /// POST /tasks -> { task: {...} }
  Future<AppTask> createTask({
    required String title,
    String? date,
    String? time,
    TaskCategory category = TaskCategory.other,
  }) async {
    final res = await _api.post(ApiConstants.tasks, data: {
      'title': title,
      'date': date,
      'time': time,
      'category': categoryToString(category),
    });
    return AppTask.fromJson(res['task'] as Map<String, dynamic>);
  }

  /// PATCH /tasks/:id -> { task: {...} }
  Future<AppTask> updateTask(
    String id, {
    String? title,
    String? date,
    String? time,
    TaskCategory? category,
    bool? isDone,
  }) async {
    final res = await _api.patch('${ApiConstants.tasks}/$id', data: {
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (time != null) 'time': time,
      if (category != null) 'category': categoryToString(category),
      if (isDone != null) 'is_done': isDone,
    });
    return AppTask.fromJson(res['task'] as Map<String, dynamic>);
  }

  /// DELETE /tasks/:id
  Future<void> deleteTask(String id) async {
    await _api.delete('${ApiConstants.tasks}/$id');
  }
}
