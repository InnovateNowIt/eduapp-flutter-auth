// lib/main.dart
// ─────────────────────────────────────────────────────────────────────────────
// Entry point — initialises Hive, wraps app in MultiProvider.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/auth_controller.dart';
import 'controllers/course_controller.dart';
import 'services/local_storage_service.dart';
import 'screens/register_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/courses/course_list_screen.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialise Hive and open the courses box before the app runs
  await LocalStorageService.init();
  runApp(const EduApp());
}

class EduApp extends StatelessWidget {
  const EduApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth — single instance across the app
        ChangeNotifierProvider<AuthController>(
          create: (_) => AuthController(),
        ),
        // Courses — single instance; survives navigation
        ChangeNotifierProvider<CourseController>(
          create: (_) => CourseController(),
        ),
      ],
      child: MaterialApp(
        title: 'EduApp — SE 8B',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: '/register',
        routes: {
          '/register': (context) => RegisterScreen(
                authController: context.read<AuthController>(),
              ),
          '/login': (context) => LoginScreen(
                authController: context.read<AuthController>(),
              ),
          '/dashboard': (context) => DashboardScreen(
                authController: context.read<AuthController>(),
              ),
          '/detail':  (context) => const DetailScreen(),
          '/courses': (context) => const CourseListScreen(),
        },
      ),
    );
  }
}
