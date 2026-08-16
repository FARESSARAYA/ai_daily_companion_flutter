import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../models/weekly_report.dart';
import '../services/analytics_service.dart';

class AnalyticsProvider extends ChangeNotifier {
  final AnalyticsService _service = AnalyticsService();

  WeeklyReport? report;
  bool isLoading = false;
  String? errorMessage;

  Future<void> load({bool forceRefresh = false}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      report = await _service.getWeeklyReport(forceRefresh: forceRefresh);
    } on ApiException catch (e) {
      errorMessage = e.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
