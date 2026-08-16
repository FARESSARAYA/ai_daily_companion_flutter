import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/weekly_report.dart';

class AnalyticsService {
  final _api = ApiClient.instance;

  /// GET /analytics/weekly -> { report: {...} }
  /// [forceRefresh] بيمرر ?refresh=true عشان يجبر السيرفر يعيد توليد التحليل
  /// حتى لو في تقرير محفوظ مسبقًا لنفس الأسبوع (نفس منطق analyticsController)
  Future<WeeklyReport> getWeeklyReport({bool forceRefresh = false}) async {
    final res = await _api.get(
      ApiConstants.weeklyAnalytics,
      query: forceRefresh ? {'refresh': 'true'} : null,
    );
    return WeeklyReport.fromJson(res['report'] as Map<String, dynamic>);
  }
}
