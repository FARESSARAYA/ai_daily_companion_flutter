import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/analytics_provider.dart';
import '../../widgets/app_feedback.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsProvider>().load();
    });
  }

  String _categoryLabel(String key) {
    switch (key) {
      case 'work':
        return 'عمل';
      case 'personal':
        return 'شخصي';
      case 'health':
        return 'صحة';
      default:
        return 'أخرى';
    }
  }

  Future<void> _refresh() async {
    final provider = context.read<AnalyticsProvider>();
    final hadReportBefore = provider.report != null;
    await provider.load(forceRefresh: true);
    if (!mounted) return;
    // لو كان في تقرير ظاهر أصلاً وفشل التحديث، نعرض SnackBar بدل ما نخفي التقرير القديم بصمت
    if (hadReportBefore && provider.errorMessage != null) {
      AppFeedback.showError(context, provider.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final analytics = context.watch<AnalyticsProvider>();
    final report = analytics.report;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: analytics.isLoading && report == null
            ? const Center(child: CircularProgressIndicator())
            : analytics.errorMessage != null && report == null
                ? ListView(
                    children: [
                      const SizedBox(height: 60),
                      FullScreenError(
                        message: analytics.errorMessage!,
                        onRetry: () => context.read<AnalyticsProvider>().load(),
                      ),
                    ],
                  )
                : report == null
                    ? const SizedBox.shrink()
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Text(
                            'أسبوع ${report.weekStart}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                report.summary,
                                textDirection: TextDirection.rtl,
                                style:
                                    const TextStyle(fontSize: 15, height: 1.5),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  label: 'المهام',
                                  value: '${report.stats.totalTasks}',
                                  icon: Icons.checklist,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  label: 'منجزة',
                                  value: '${report.stats.completedTasks}',
                                  icon: Icons.check_circle_outline,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  label: 'رسائل',
                                  value: '${report.stats.messagesSent}',
                                  icon: Icons.chat_bubble_outline,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text('نسبة الإنجاز',
                              style: Theme.of(context).textTheme.titleSmall),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: report.stats.completionRate / 100,
                              minHeight: 10,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('${report.stats.completionRate}%'),
                          if (report.stats.tasksByCategory.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Text('توزيع المهام',
                                style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: report.stats.tasksByCategory.entries
                                  .map((e) => Chip(
                                        label: Text(
                                            '${_categoryLabel(e.key)}: ${e.value}'),
                                      ))
                                  .toList(),
                            ),
                          ],
                          if (report.insights.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Text('ملاحظات',
                                style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 8),
                            ...report.insights.map(
                              (i) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.lightbulb_outline,
                                        size: 18, color: Colors.amber),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(i,
                                          textDirection: TextDirection.rtl),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: Colors.indigo),
            const SizedBox(height: 6),
            Text(value,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}
