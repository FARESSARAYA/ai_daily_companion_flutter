/// يطابق شكل { report: { weekStart, summary, insights, stats, generatedAt } }
/// يلي يرجعه GET /analytics/weekly
class WeeklyStats {
  final String weekStart;
  final int totalTasks;
  final int completedTasks;
  final int completionRate; // نسبة مئوية (0-100)
  final Map<String, int> tasksByCategory;
  final int messagesSent;

  WeeklyStats({
    required this.weekStart,
    required this.totalTasks,
    required this.completedTasks,
    required this.completionRate,
    required this.tasksByCategory,
    required this.messagesSent,
  });

  factory WeeklyStats.fromJson(Map<String, dynamic> json) {
    final rawCategories = json['tasks_by_category'] as Map<String, dynamic>? ?? {};
    return WeeklyStats(
      weekStart: json['week_start'] as String,
      totalTasks: json['total_tasks'] as int? ?? 0,
      completedTasks: json['completed_tasks'] as int? ?? 0,
      completionRate: json['completion_rate'] as int? ?? 0,
      tasksByCategory: rawCategories.map((k, v) => MapEntry(k, v as int)),
      messagesSent: json['messages_sent'] as int? ?? 0,
    );
  }
}

class WeeklyReport {
  final String weekStart;
  final String summary;
  final List<String> insights;
  final WeeklyStats stats;
  final DateTime generatedAt;

  WeeklyReport({
    required this.weekStart,
    required this.summary,
    required this.insights,
    required this.stats,
    required this.generatedAt,
  });

  factory WeeklyReport.fromJson(Map<String, dynamic> json) {
    return WeeklyReport(
      weekStart: json['weekStart'] as String,
      summary: json['summary'] as String,
      insights: (json['insights'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      stats: WeeklyStats.fromJson(json['stats'] as Map<String, dynamic>),
      generatedAt: DateTime.parse(json['generatedAt'] as String),
    );
  }
}
