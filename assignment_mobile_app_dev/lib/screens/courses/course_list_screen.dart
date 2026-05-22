// lib/screens/courses/course_list_screen.dart

import 'package:flutter/material.dart';
import '../../controllers/course_controller.dart';
import '../../models/course_model.dart';
import '../../utils/app_theme.dart';
import '../../enums/api_state.dart';
import 'course_form_screen.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  final CourseController _ctrl = CourseController();

  @override
  void initState() {
    super.initState();
    _ctrl.loadCourses();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // ── Delete with confirmation ──────────────────────────────────────
  Future<void> _confirmDelete(CourseModel c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.white,
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.delete_rounded, color: AppTheme.errorColor, size: 30),
            ),
            const SizedBox(height: 16),
            const Text('Delete Course?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            Text(
              '"${c.title.length > 40 ? '${c.title.substring(0, 40)}…' : c.title}"',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            const Text('This action cannot be undone.',
                style: TextStyle(color: AppTheme.errorColor, fontSize: 12)),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context, false),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text('Cancel',
                          style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context, true),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFFF4757), Color(0xFFFF6B81)]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text('Delete',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );

    if (ok == true && mounted) {
      final success = await _ctrl.deleteCourse(c.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(success ? 'Course deleted successfully.' : (_ctrl.error ?? 'Failed to delete.')),
          backgroundColor: success ? AppTheme.successColor : AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    }
  }

  // ── Navigate to add/edit form ─────────────────────────────────────
  Future<void> _openForm({CourseModel? existing}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseFormScreen(
          controller: _ctrl,
          existing: existing,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppTheme.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
                child: Stack(children: [
                  Positioned(top: -40, right: -40,
                    child: Container(width: 160, height: 160,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.accent.withOpacity(0.2)))),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('JSONPlaceholder API',
                            style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(height: 6),
                        const Text('API Courses', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                        const Text('Full CRUD — Create, Read, Update, Delete',
                          style: TextStyle(color: Colors.white60, fontSize: 12)),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          ),

          // ── Body ─────────────────────────────────────────────────
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              if (_ctrl.isLoading && _ctrl.courses.isEmpty) {
                return const SliverFillRemaining(child: _LoadingView());
              }
              if (_ctrl.state == ApiState.error && _ctrl.courses.isEmpty) {
                return SliverFillRemaining(
                  child: _ErrorView(
                    message: _ctrl.error ?? 'Something went wrong.',
                    onRetry: _ctrl.loadCourses,
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) {
                    if (i == 0) {
                      return _buildHeaderBar(_ctrl.courses.length);
                    }
                    final course = _ctrl.courses[i - 1];
                    return _CourseCard(
                      course: course,
                      index: i - 1,
                      onEdit: () => _openForm(existing: course),
                      onDelete: () => _confirmDelete(course),
                    );
                  },
                  childCount: _ctrl.courses.length + 1,
                ),
              );
            },
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),

      // ── FAB: Add course ──────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppTheme.accent,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Course',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildHeaderBar(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(children: [
        Expanded(
          child: Text('$count courses loaded',
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        ),
        if (_ctrl.isLoading)
          const SizedBox(width: 18, height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accent)),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _ctrl.loadCourses,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.refresh_rounded, size: 14, color: AppTheme.accent),
              SizedBox(width: 4),
              Text('Refresh', style: TextStyle(fontSize: 12, color: AppTheme.accent, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ── Course Card ───────────────────────────────────────────────────────────────

class _CourseCard extends StatelessWidget {
  final CourseModel course;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CourseCard({
    required this.course,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  static const _gradients = [
    AppTheme.accentGradient,
    AppTheme.highlightGradient,
    AppTheme.tealGradient,
  ];

  @override
  Widget build(BuildContext context) {
    final grad = _gradients[index % _gradients.length];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(children: [
          // Top strip with gradient
          Container(
            height: 6,
            decoration: BoxDecoration(
              gradient: grad,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                // ID badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: grad,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('#${course.id}',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    course.title.length > 1
                        ? course.title[0].toUpperCase() + course.title.substring(1)
                        : course.title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              Text(
                course.body,
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.5),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(children: [
                // Edit button
                Expanded(
                  child: GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: grad,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                        SizedBox(width: 5),
                        Text('Edit', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Delete button
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, color: AppTheme.errorColor, size: 18),
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ── Loading & Error Views ─────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 70, height: 70,
        decoration: BoxDecoration(
          gradient: AppTheme.accentGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.cloud_download_rounded, color: Colors.white, size: 34),
      ),
      const SizedBox(height: 20),
      const CircularProgressIndicator(color: AppTheme.accent),
      const SizedBox(height: 16),
      const Text('Fetching courses from API…',
        style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
      const SizedBox(height: 4),
      const Text('jsonplaceholder.typicode.com',
        style: TextStyle(color: AppTheme.textLight, fontSize: 12)),
    ]);
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 70, height: 70,
          decoration: BoxDecoration(
            color: AppTheme.errorColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.wifi_off_rounded, color: AppTheme.errorColor, size: 34),
        ),
        const SizedBox(height: 16),
        const Text('Failed to load courses',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        const SizedBox(height: 8),
        Text(message,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          textAlign: TextAlign.center),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Try Again'),
        ),
      ]),
    );
  }
}
