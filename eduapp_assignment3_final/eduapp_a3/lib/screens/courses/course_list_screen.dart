// lib/screens/courses/course_list_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// COURSE LIST SCREEN
// Uses Provider (Consumer / context.watch) instead of AnimatedBuilder.
// Features: pull-to-refresh, search/filter, offline banner, empty state,
//           optimistic delete with snackbar rollback notification.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/course_controller.dart';
import '../../models/course_model.dart';
import '../../utils/app_theme.dart';
import '../../enums/api_state.dart';
import '../../widgets/offline_banner.dart';
import 'course_form_screen.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _searchVisible = false;

  @override
  void initState() {
    super.initState();
    // Load courses on first mount
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseController>().loadCourses();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Delete with confirmation ──────────────────────────────────────
  Future<void> _confirmDelete(CourseModel c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
              child: const Icon(Icons.delete_rounded,
                  color: AppTheme.errorColor, size: 30),
            ),
            const SizedBox(height: 16),
            const Text('Delete Course?',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            Text(
              '"${c.title.length > 40 ? '${c.title.substring(0, 40)}…' : c.title}"',
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            const Text('This action cannot be undone.',
                style: TextStyle(
                    color: AppTheme.errorColor, fontSize: 12)),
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
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textSecondary)),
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
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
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
      // Optimistic delete — UI updates immediately
      final success =
          await context.read<CourseController>().deleteCourse(c.id);
      if (mounted) {
        final ctrl = context.read<CourseController>();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(success
              ? 'Course deleted.'
              : (ctrl.error ?? 'Failed to delete — changes rolled back.')),
          backgroundColor:
              success ? AppTheme.successColor : AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    }
  }

  // ── Toggle search bar ─────────────────────────────────────────────
  void _toggleSearch() {
    setState(() => _searchVisible = !_searchVisible);
    if (!_searchVisible) {
      _searchCtrl.clear();
      context.read<CourseController>().clearSearch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: Consumer<CourseController>(
        builder: (context, ctrl, _) {
          return RefreshIndicator(
            color: AppTheme.accent,
            onRefresh: ctrl.refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // ── App Bar ────────────────────────────────────────
                SliverAppBar(
                  expandedHeight: 160,
                  pinned: true,
                  backgroundColor: AppTheme.primary,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 18),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    IconButton(
                      icon: Icon(
                        _searchVisible
                            ? Icons.search_off_rounded
                            : Icons.search_rounded,
                        color: Colors.white,
                      ),
                      onPressed: _toggleSearch,
                      tooltip: 'Search courses',
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                          gradient: AppTheme.primaryGradient),
                      child: Stack(children: [
                        Positioned(
                            top: -40,
                            right: -40,
                            child: Container(
                                width: 160,
                                height: 160,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppTheme.accent
                                        .withOpacity(0.2)))),
                        SafeArea(
                          child: Padding(
                            padding:
                                const EdgeInsets.fromLTRB(24, 16, 24, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accent.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        ctrl.isOffline
                                            ? Icons.wifi_off_rounded
                                            : Icons.cloud_done_rounded,
                                        size: 11,
                                        color: ctrl.isOffline
                                            ? AppTheme.warningColor
                                            : Colors.white70,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        ctrl.isOffline
                                            ? 'Offline — Cached Data'
                                            : 'JSONPlaceholder API',
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text('API Courses',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900)),
                                const Text(
                                    'Offline-first · CRUD · Search · Sync',
                                    style: TextStyle(
                                        color: Colors.white60,
                                        fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),

                // ── Offline Banner ─────────────────────────────────
                if (ctrl.isOffline)
                  const SliverToBoxAdapter(child: OfflineBanner()),

                // ── Search Bar ─────────────────────────────────────
                if (_searchVisible)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      // ValueListenableBuilder ensures suffix X icon
                      // appears/disappears as the user types
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _searchCtrl,
                        builder: (context, value, _) {
                          return TextField(
                            controller: _searchCtrl,
                            autofocus: true,
                            onChanged: ctrl.setSearchQuery,
                            style: const TextStyle(
                                color: AppTheme.textPrimary, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Search by title, description or ID…',
                              prefixIcon: const Icon(Icons.search_rounded,
                                  size: 20, color: AppTheme.accent),
                              suffixIcon: value.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear_rounded,
                                          size: 18,
                                          color: AppTheme.textSecondary),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        ctrl.clearSearch();
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none),
                              enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: AppTheme.accent, width: 1.5)),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                // ── Body ──────────────────────────────────────────
                _buildBody(ctrl),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        },
      ),
      // ── FAB ─────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const CourseFormScreen()),
        ),
        backgroundColor: AppTheme.accent,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Course',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildBody(CourseController ctrl) {
    // ── Loading (first load, no data yet) ────────────────────────
    if (ctrl.isLoading && ctrl.allCourses.isEmpty) {
      return const SliverFillRemaining(child: _LoadingView());
    }

    // ── Error, no data ───────────────────────────────────────────
    if (ctrl.state == ApiState.error && ctrl.allCourses.isEmpty) {
      return SliverFillRemaining(
        child: _ErrorView(
          message: ctrl.error ?? 'Something went wrong.',
          onRetry: ctrl.loadCourses,
        ),
      );
    }

    final visible = ctrl.courses;

    // ── Empty state (search returned nothing) ────────────────────
    if (visible.isEmpty && ctrl.searchQuery.isNotEmpty) {
      return SliverFillRemaining(
        child: _EmptySearchView(query: ctrl.searchQuery),
      );
    }

    // ── Empty state (no courses at all) ──────────────────────────
    if (visible.isEmpty) {
      return SliverFillRemaining(
        child: _EmptyView(onAdd: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CourseFormScreen()),
        )),
      );
    }

    // ── List ─────────────────────────────────────────────────────
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (ctx, i) {
          if (i == 0) return _buildHeaderBar(ctrl);
          final course = visible[i - 1];
          return _CourseCard(
            course: course,
            index: i - 1,
            onEdit: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => CourseFormScreen(existing: course)),
            ),
            onDelete: () => _confirmDelete(course),
          );
        },
        childCount: visible.length + 1,
      ),
    );
  }

  Widget _buildHeaderBar(CourseController ctrl) {
    final filtered = ctrl.courses.length;
    final total    = ctrl.allCourses.length;
    final label = ctrl.searchQuery.isNotEmpty
        ? '$filtered of $total courses'
        : '$total courses loaded';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(children: [
        Expanded(
          child: Text(label,
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textSecondary)),
        ),
        if (ctrl.isLoading)
          const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppTheme.accent)),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: ctrl.loadCourses,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.refresh_rounded, size: 14, color: AppTheme.accent),
              SizedBox(width: 4),
              Text('Refresh',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.accent,
                      fontWeight: FontWeight.w600)),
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
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: grad,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('#${course.id}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    course.title.length > 1
                        ? course.title[0].toUpperCase() +
                            course.title.substring(1)
                        : course.title,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              Text(
                course.body,
                style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    height: 1.5),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: grad,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.edit_rounded,
                                color: Colors.white, size: 14),
                            SizedBox(width: 5),
                            Text('Edit',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700)),
                          ]),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.delete_outline_rounded,
                        color: AppTheme.errorColor, size: 18),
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

// ── Supplemental Views ────────────────────────────────────────────────────────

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
        child: const Icon(Icons.cloud_download_rounded,
            color: Colors.white, size: 34),
      ),
      const SizedBox(height: 20),
      const CircularProgressIndicator(color: AppTheme.accent),
      const SizedBox(height: 16),
      const Text('Fetching courses…',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
      const SizedBox(height: 4),
      const Text('Checking local cache if offline',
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
          child: const Icon(Icons.wifi_off_rounded,
              color: AppTheme.errorColor, size: 34),
        ),
        const SizedBox(height: 16),
        const Text('Failed to load courses',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary)),
        const SizedBox(height: 8),
        Text(message,
            style: const TextStyle(
                color: AppTheme.textSecondary, fontSize: 13),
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

class _EmptySearchView extends StatelessWidget {
  final String query;
  const _EmptySearchView({required this.query});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 70, height: 70,
          decoration: BoxDecoration(
            color: AppTheme.accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.search_off_rounded,
              color: AppTheme.accent, size: 34),
        ),
        const SizedBox(height: 16),
        const Text('No results found',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary)),
        const SizedBox(height: 8),
        Text('No courses matched "$query"',
            style: const TextStyle(
                color: AppTheme.textSecondary, fontSize: 13),
            textAlign: TextAlign.center),
      ]),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyView({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 70, height: 70,
          decoration: BoxDecoration(
            color: AppTheme.accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.library_books_rounded,
              color: AppTheme.accent, size: 34),
        ),
        const SizedBox(height: 16),
        const Text('No courses yet',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary)),
        const SizedBox(height: 8),
        const Text('Tap the button below to add your first course.',
            style: TextStyle(
                color: AppTheme.textSecondary, fontSize: 13),
            textAlign: TextAlign.center),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add Course'),
        ),
      ]),
    );
  }
}
