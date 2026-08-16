import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../analytics/analytics_screen.dart';
import '../auth/login_screen.dart';
import '../chat/chat_screen.dart';
import '../tasks/tasks_screen.dart';

/// الحاوية الرئيسية بعد تسجيل الدخول - تبديل بين الشات والمهام عبر شريط سفلي
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final _screens = const [
    ChatScreen(),
    TasksScreen(),
    AnalyticsScreen(),
  ];

  final _titles = const ['المحادثة', 'مهامي', 'التحليل الأسبوعي'];

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: user?.name ?? user?.email ?? 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'المحادثة'),
          NavigationDestination(icon: Icon(Icons.checklist_outlined), label: 'المهام'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'التحليل'),
        ],
      ),
    );
  }
}
