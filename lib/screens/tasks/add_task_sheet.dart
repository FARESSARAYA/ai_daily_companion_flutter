import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../widgets/app_feedback.dart';

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // تبويب الإضافة اليدوية
  final _titleCtrl = TextEditingController();
  DateTime? _pickedDate;
  TimeOfDay? _pickedTime;
  TaskCategory _category = TaskCategory.other;
  String? _titleValidationError;

  // تبويب الاستخراج عبر AI
  final _freeTextCtrl = TextEditingController();
  ExtractedTask? _extracted;
  bool _isExtracting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleCtrl.dispose();
    _freeTextCtrl.dispose();
    super.dispose();
  }

  String? get _dateStr => _pickedDate == null
      ? null
      : '${_pickedDate!.year.toString().padLeft(4, '0')}-'
          '${_pickedDate!.month.toString().padLeft(2, '0')}-'
          '${_pickedDate!.day.toString().padLeft(2, '0')}';

  String? get _timeStr => _pickedTime == null
      ? null
      : '${_pickedTime!.hour.toString().padLeft(2, '0')}:'
          '${_pickedTime!.minute.toString().padLeft(2, '0')}';

  Future<void> _saveManual() async {
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _titleValidationError = 'لازم تكتب عنوان للمهمة أولاً');
      return;
    }
    setState(() => _titleValidationError = null);

    final provider = context.read<TaskProvider>();
    final ok = await provider.addTask(
      title: _titleCtrl.text.trim(),
      date: _dateStr,
      time: _timeStr,
      category: _category,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      AppFeedback.showSuccess(context, 'تمت إضافة المهمة');
    }
    // لو فشل، السبب رح يبين تلقائيًا كـ InlineErrorBanner جوا نفس التبويب (build يعيد قراءة errorMessage)
  }

  Future<void> _extract() async {
    if (_freeTextCtrl.text.trim().isEmpty) return;
    setState(() => _isExtracting = true);
    final result = await context
        .read<TaskProvider>()
        .extractFromText(_freeTextCtrl.text.trim());
    setState(() {
      _extracted = result;
      _isExtracting = false;
    });
  }

  Future<void> _saveExtracted() async {
    if (_extracted == null) return;
    final provider = context.read<TaskProvider>();
    final ok = await provider.addTask(
      title: _extracted!.title,
      date: _extracted!.date,
      time: _extracted!.time,
      category: _extracted!.category,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      AppFeedback.showSuccess(context, 'تمت إضافة المهمة');
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'إضافة يدوية'),
                Tab(text: 'من نص حر (AI)'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildManualTab(scrollController, taskProvider),
                  _buildAiTab(scrollController, taskProvider),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildManualTab(
      ScrollController scrollController, TaskProvider taskProvider) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _titleCtrl,
          textDirection: TextDirection.rtl,
          decoration: InputDecoration(
            labelText: 'عنوان المهمة',
            border: const OutlineInputBorder(),
            errorText: _titleValidationError,
          ),
          onChanged: (_) {
            if (_titleValidationError != null)
              setState(() => _titleValidationError = null);
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(_dateStr ?? 'اختر تاريخ'),
                onPressed: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: DateTime(now.year - 1),
                    lastDate: DateTime(now.year + 3),
                  );
                  if (picked != null) setState(() => _pickedDate = picked);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.access_time, size: 18),
                label: Text(_timeStr ?? 'اختر وقت'),
                onPressed: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (picked != null) setState(() => _pickedTime = picked);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<TaskCategory>(
          initialValue: _category,
          decoration: const InputDecoration(
              labelText: 'الفئة', border: OutlineInputBorder()),
          items: TaskCategory.values
              .map((c) =>
                  DropdownMenuItem(value: c, child: Text(_categoryLabel(c))))
              .toList(),
          onChanged: (v) => setState(() => _category = v ?? TaskCategory.other),
        ),
        if (taskProvider.errorMessage != null) ...[
          const SizedBox(height: 16),
          InlineErrorBanner(message: taskProvider.errorMessage!),
        ],
        const SizedBox(height: 24),
        FilledButton(onPressed: _saveManual, child: const Text('حفظ المهمة')),
      ],
    );
  }

  Widget _buildAiTab(
      ScrollController scrollController, TaskProvider taskProvider) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'اكتب جملة حرة متل "اجتماع بكرة الساعة 5" وراح يستخرجها المساعد الذكي كمهمة منظّمة',
          textDirection: TextDirection.rtl,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _freeTextCtrl,
          textDirection: TextDirection.rtl,
          maxLines: 2,
          decoration: const InputDecoration(
              hintText: 'اكتب هون...', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: _isExtracting ? null : _extract,
          child: _isExtracting
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('استخرج المهمة'),
        ),
        if (taskProvider.errorMessage != null) ...[
          const SizedBox(height: 12),
          InlineErrorBanner(message: taskProvider.errorMessage!),
        ],
        if (_extracted != null) ...[
          const Divider(height: 32),
          Text('راجع المهمة قبل الحفظ:',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_extracted!.title, textDirection: TextDirection.rtl),
                  if (_extracted!.date != null)
                    Text('التاريخ: ${_extracted!.date}'),
                  if (_extracted!.time != null)
                    Text('الوقت: ${_extracted!.time}'),
                  Text('الفئة: ${_categoryLabel(_extracted!.category)}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: _saveExtracted, child: const Text('حفظ المهمة')),
        ],
      ],
    );
  }

  String _categoryLabel(TaskCategory c) {
    switch (c) {
      case TaskCategory.work:
        return 'عمل';
      case TaskCategory.personal:
        return 'شخصي';
      case TaskCategory.health:
        return 'صحة';
      case TaskCategory.other:
        return 'أخرى';
    }
  }
}
