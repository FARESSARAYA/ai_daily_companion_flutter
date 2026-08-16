import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';
import 'add_task_sheet.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => context.read<TaskProvider>().loadTasks(),
        child: taskProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : taskProvider.tasks.isEmpty
                ? ListView(
                    // ListView عشان الـ RefreshIndicator يشتغل حتى لو القائمة فاضية
                    children: const [
                      SizedBox(height: 120),
                      Center(child: Text('ما في مهام بعد، ضيف أول مهمة إلك 👇')),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: taskProvider.tasks.length,
                    itemBuilder: (context, i) {
                      final task = taskProvider.tasks[i];
                      return _TaskTile(task: task);
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const AddTaskSheet(),
        ),
        icon: const Icon(Icons.add),
        label: const Text('مهمة جديدة'),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final AppTask task;
  const _TaskTile({required this.task});

  IconData _categoryIcon(TaskCategory c) {
    switch (c) {
      case TaskCategory.work:
        return Icons.work_outline;
      case TaskCategory.personal:
        return Icons.person_outline;
      case TaskCategory.health:
        return Icons.favorite_outline;
      case TaskCategory.other:
        return Icons.label_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final subtitleParts = [
      if (task.date != null) task.date!,
      if (task.time != null) task.time!,
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Checkbox(
          value: task.isDone,
          onChanged: (_) => context.read<TaskProvider>().toggleDone(task),
        ),
        title: Text(
          task.title,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            decoration: task.isDone ? TextDecoration.lineThrough : null,
            color: task.isDone ? Colors.grey : null,
          ),
        ),
        subtitle: subtitleParts.isEmpty
            ? null
            : Text(subtitleParts.join(' - '), textDirection: TextDirection.rtl),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_categoryIcon(task.category), size: 18, color: Colors.grey),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () => context.read<TaskProvider>().deleteTask(task.id),
            ),
          ],
        ),
      ),
    );
  }
}
