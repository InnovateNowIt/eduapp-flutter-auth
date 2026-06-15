// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../models/subject_model.dart';
import '../utils/app_theme.dart';
import 'courses/course_list_screen.dart';

class DashboardScreen extends StatelessWidget {
  final AuthController authController;
  const DashboardScreen({super.key, required this.authController});

  @override
  Widget build(BuildContext context) {
    final user = authController.currentUser;
    final subjects = SubjectModel.sampleSubjects;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: CustomScrollView(
        slivers: [
          // ── Colorful App Bar ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppTheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
                child: Stack(
                  children: [
                    // Decorative circles
                    Positioned(top: -50, right: -50,
                      child: Container(width: 200, height: 200,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.accent.withOpacity(0.25)))),
                    Positioned(bottom: -20, left: -30,
                      child: Container(width: 150, height: 150,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.highlight.withOpacity(0.2)))),
                    Positioned(top: 60, right: 100,
                      child: Container(width: 60, height: 60,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.teal.withOpacity(0.2)))),

                    SafeArea(child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Top row ──────────────────────────────────
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            // Logo
                            Row(children: [
                              Container(
                                width: 38, height: 38,
                                decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accentLight]), borderRadius: BorderRadius.circular(11)),
                                child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
                              ),
                              const SizedBox(width: 10),
                              const Text('EduApp', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                            ]),
                            // Logout
                            GestureDetector(
                              onTap: () => _showLogoutDialog(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppTheme.highlight.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppTheme.highlight.withOpacity(0.5)),
                                ),
                                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(Icons.logout_rounded, color: Colors.white, size: 15),
                                  SizedBox(width: 6),
                                  Text('Logout', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                                ]),
                              ),
                            ),
                          ]),
                          const SizedBox(height: 20),

                          // ── Avatar + greeting ─────────────────────────
                          Row(children: [
                            // Gradient avatar
                            Container(
                              width: 60, height: 60,
                              decoration: const BoxDecoration(gradient: AppTheme.highlightGradient, shape: BoxShape.circle),
                              child: Center(child: Text(user?.initials ?? 'U',
                                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900))),
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Hello, ${user?.firstName ?? 'Student'}! 👋',
                                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 3),
                                Text(user?.email ?? '', style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 13), overflow: TextOverflow.ellipsis),
                              ],
                            )),
                          ]),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
          ),

          // ── Stats row ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    _statCard('3', 'Subjects', Icons.menu_book_rounded, AppTheme.accent, AppTheme.accentGradient),
                    const SizedBox(width: 10),
                    _statCard('SE 8B', 'Class', Icons.groups_rounded, AppTheme.highlight, AppTheme.highlightGradient),
                    const SizedBox(width: 10),
                    _statCard(user?.gender.label.split(' ').first ?? '–', 'Gender', Icons.person_rounded, AppTheme.teal, AppTheme.tealGradient),
                  ]),
                  const SizedBox(height: 20),

                  // API Courses Banner
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CourseListScreen())),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0D0D2B), Color(0xFF2D1B8E)]),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
                      ),
                      child: Row(children: [
                        Container(width: 52, height: 52,
                          decoration: BoxDecoration(gradient: AppTheme.accentGradient, borderRadius: BorderRadius.circular(14)),
                          child: const Icon(Icons.api_rounded, color: Colors.white, size: 26)),
                        const SizedBox(width: 14),
                        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('API Courses', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                          SizedBox(height: 2),
                          Text('CRUD — GET, POST, PUT, DELETE', style: TextStyle(color: Colors.white54, fontSize: 11)),
                          SizedBox(height: 4),
                          Text('jsonplaceholder.typicode.com', style: TextStyle(color: Color(0xFF9B80FF), fontSize: 10, fontWeight: FontWeight.w600)),
                        ])),
                        Container(width: 34, height: 34,
                          decoration: BoxDecoration(gradient: AppTheme.accentGradient, borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Section header
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Your Subjects', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                      child: const Text('Tap to explore', style: TextStyle(fontSize: 11, color: AppTheme.accent, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // ── Subject cards ─────────────────────────────────────────────
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => _subjectCard(ctx, subjects[i], i),
              childCount: subjects.length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color, LinearGradient grad) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: color.withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 36, height: 36,
            decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: Colors.white, size: 18)),
          const SizedBox(height: 10),
          Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ]),
      ),
    );
  }

  Widget _subjectCard(BuildContext context, SubjectModel s, int i) {
    final List<LinearGradient> grads = [AppTheme.accentGradient, AppTheme.highlightGradient, AppTheme.tealGradient];
    final List<Color> colors = [AppTheme.accent, AppTheme.highlight, AppTheme.teal];
    final grad = grads[i % grads.length];
    final color = colors[i % colors.length];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
      child: GestureDetector(
        onTap: () => Navigator.of(context).pushNamed('/detail', arguments: s),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: color.withOpacity(0.12), blurRadius: 18, offset: const Offset(0, 6))],
          ),
          child: Row(children: [
            // Gradient banner strip
            Container(
              width: 72, height: 100,
              decoration: BoxDecoration(
                gradient: grad,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(22), bottomLeft: Radius.circular(22)),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(s.emoji, style: const TextStyle(fontSize: 30)),
                const SizedBox(height: 4),
                Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
              ]),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, height: 1.3)),
                  const SizedBox(height: 5),
                  Row(children: [
                    Icon(Icons.person_outline_rounded, size: 12, color: AppTheme.textLight),
                    const SizedBox(width: 4),
                    Expanded(child: Text(s.instructor, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary), overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.schedule_rounded, size: 12, color: color),
                    const SizedBox(width: 4),
                    Expanded(child: Text(s.schedule, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                  ]),
                ]),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 16),
              width: 32, height: 32,
              decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 13),
            ),
          ]),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: Colors.white),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 60, height: 60,
              decoration: BoxDecoration(color: AppTheme.errorColor.withOpacity(0.1), borderRadius: BorderRadius.circular(18)),
              child: const Icon(Icons.logout_rounded, color: AppTheme.errorColor, size: 30)),
            const SizedBox(height: 18),
            const Text('Logout?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            const Text('Are you sure you want to logout?', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(height: 48,
                  decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14)),
                  child: const Center(child: Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textSecondary)))),
              )),
              const SizedBox(width: 12),
              Expanded(child: GestureDetector(
                onTap: () async {
                  Navigator.pop(context);
                  await authController.logout();
                  if (context.mounted) Navigator.of(context).pushReplacementNamed('/login');
                },
                child: Container(height: 48,
                  decoration: BoxDecoration(gradient: AppTheme.highlightGradient, borderRadius: BorderRadius.circular(14)),
                  child: const Center(child: Text('Logout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)))),
              )),
            ]),
          ]),
        ),
      ),
    );
  }
}
