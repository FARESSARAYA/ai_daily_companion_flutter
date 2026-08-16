/// يطابق حقول Task بالباك إند: title, date (YYYY-MM-DD), time (HH:MM),
/// category (work | personal | health | other), is_done
enum TaskCategory { work, personal, health, other }

TaskCategory categoryFromString(String? value) {
  switch (value) {
    case 'work':
      return TaskCategory.work;
    case 'personal':
      return TaskCategory.personal;
    case 'health':
      return TaskCategory.health;
    default:
      return TaskCategory.other;
  }
}

String categoryToString(TaskCategory c) => c.name;

class AppTask {
  final String id;
  final String title;
  final String? date; // "YYYY-MM-DD" أو null
  final String? time; // "HH:MM" أو null
  final TaskCategory category;
  final bool isDone;

  AppTask({
    required this.id,
    required this.title,
    this.date,
    this.time,
    required this.category,
    required this.isDone,
  });

  factory AppTask.fromJson(Map<String, dynamic> json) {
    return AppTask(
      id: json['id'].toString(),
      title: json['title'] as String,
      date: json['date'] as String?,
      time: json['time'] as String?,
      category: categoryFromString(json['category'] as String?),
      isDone: json['is_done'] == true,
    );
  }

  AppTask copyWith({
    String? title,
    String? date,
    String? time,
    TaskCategory? category,
    bool? isDone,
  }) {
    return AppTask(
      id: id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
    );
  }
}

/// نتيجة استخراج المهمة من نص حر عبر /tasks/from-text
/// (غير محفوظة بعد - المستخدم لازم يراجعها ويأكدها)
class ExtractedTask {
  final String title;
  final String? date;
  final String? time;
  final TaskCategory category;

  ExtractedTask({
    required this.title,
    this.date,
    this.time,
    required this.category,
  });

  factory ExtractedTask.fromJson(Map<String, dynamic> json) {
    return ExtractedTask(
      title: json['title'] as String,
      date: json['date'] as String?,
      time: json['time'] as String?,
      category: categoryFromString(json['category'] as String?),
    );
  }
}
