// lib/main.dart

import 'package:flutter/material.dart';
import 'controllers/auth_controller.dart';
import 'screens/register_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/courses/course_list_screen.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const EduApp());
}

class EduApp extends StatefulWidget {
  const EduApp({super.key});

  @override
  State<EduApp> createState() => _EduAppState();
}

class _EduAppState extends State<EduApp> {
  final AuthController _authController = AuthController();

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduApp — SE 8B',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: '/register',
      routes: {
        '/register':    (context) => RegisterScreen(authController: _authController),
        '/login':       (context) => LoginScreen(authController: _authController),
        '/dashboard':   (context) => DashboardScreen(authController: _authController),
        '/detail':      (context) => const DetailScreen(),
        '/courses':     (context) => const CourseListScreen(),
      },
    );
  }
}
