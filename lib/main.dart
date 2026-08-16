import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/task_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/analytics_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_shell.dart';

void main() {
  runApp(const AppRoot());
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..tryAutoLogin()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
      ],
      child: MaterialApp(
        title: 'مساعد يومي ذكي',
        debugShowCheckedModeBanner: false,
        // دعم الاتجاه من اليمين لليسار للواجهة كلها
        locale: const Locale('ar'),
        localizationsDelegates: const [
          // ملاحظة: لو بدك ترجمة كاملة لعناصر Material (زي زر "إلغاء" بالـ DatePicker)
          // ضيف حزمة flutter_localizations بالـ pubspec وفعّل GlobalMaterialLocalizations.delegate
        ],
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
          fontFamily: 'Cairo', // اختياري: ضيف خط عربي بالـ pubspec لو بدك، وإلا رح يستخدم الخط الافتراضي
        ),
        builder: (context, child) {
          // يفرض RTL على كل التطبيق بغض النظر عن لغة النظام
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          );
        },
        home: const _StartupGate(),
      ),
    );
  }
}

/// يقرر أي شاشة يفتح أول ما التطبيق يشتغل: تسجيل دخول ولا الصفحة الرئيسية
/// بناءً على وجود توكن صالح (يتفحص عبر AuthProvider.tryAutoLogin بالـ main)
class _StartupGate extends StatelessWidget {
  const _StartupGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    switch (auth.status) {
      case AuthStatus.unknown:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AuthStatus.authenticated:
        return const HomeShell();
      case AuthStatus.unauthenticated:
        return const LoginScreen();
    }
  }
}
