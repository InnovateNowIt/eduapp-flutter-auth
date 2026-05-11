// lib/screens/detail_screen.dart
import 'package:flutter/material.dart';
import '../models/subject_model.dart';
import '../utils/app_theme.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final subject = ModalRoute.of(context)!.settings.arguments as SubjectModel;
    final List<LinearGradient> grads = [AppTheme.accentGradient, AppTheme.highlightGradient, AppTheme.tealGradient];
    final int idx = int.parse(subject.id) - 1;
    final grad = grads[idx % grads.length];
    final List<Color> colors = [AppTheme.accent, AppTheme.highlight, AppTheme.teal];
    final color = colors[idx % colors.length];

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: CustomScrollView(
        slivers: [
          // ── Colorful App Bar Banner ───────────────────────────────────
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppTheme.primary,
            leading: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.3))),
                child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 17),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(subject.name, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
              background: Container(
                decoration: BoxDecoration(gradient: grad),
                child: Stack(
                  children: [
                    // Decorative shapes
                    Positioned(top: -60, right: -60, child: Container(width: 220, height: 220, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.08)))),
                    Positioned(bottom: 40, left: -40, child: Container(width: 160, height: 160, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withOpacity(0.08)))),
                    Positioned(top: 60, left: 160, child: Container(width: 80, height: 80, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.06)))),
                    // Center content
                    Center(child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 50),
                        // Emoji in glass card
                        Container(
                          width: 90, height: 90,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                          ),
                          child: Center(child: Text(subject.emoji, style: const TextStyle(fontSize: 46))),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                          child: Text(subject.credits, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    )),
                  ],
                ),
              ),
            ),
          ),

          // ── Content ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subject name + instructor
                  Text(subject.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary, height: 1.2)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Container(width: 28, height: 28,
                      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                      child: Icon(Icons.person_outline_rounded, color: color, size: 15)),
                    const SizedBox(width: 8),
                    Text(subject.instructor, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                  ]),
                  const SizedBox(height: 20),

                  // ── Chips row ──────────────────────────────────────────
                  Row(children: [
                    _chip(Icons.credit_score_outlined, subject.credits, color),
                    const SizedBox(width: 10),
                    _chip(Icons.location_on_outlined, subject.room.split('—').first.trim(), AppTheme.highlight),
                  ]),
                  const SizedBox(height: 22),

                  // ── Course Overview ────────────────────────────────────
                  _section(
                    title: 'Course Overview',
                    icon: Icons.description_outlined,
                    color: AppTheme.accent,
                    child: Text(subject.description, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.75)),
                  ),
                  const SizedBox(height: 16),

                  // ── Schedule ───────────────────────────────────────────
                  _section(
                    title: 'Schedule & Venue',
                    icon: Icons.schedule_rounded,
                    color: AppTheme.highlight,
                    child: Column(children: [
                      _scheduleRow(Icons.access_time_rounded, 'Class Timing', subject.schedule, AppTheme.accent),
                      const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: AppTheme.inputBorder, height: 1)),
                      _scheduleRow(Icons.room_outlined, 'Location', subject.room, AppTheme.highlight),
                      const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: AppTheme.inputBorder, height: 1)),
                      _scheduleRow(Icons.school_outlined, 'Credit Hours', subject.credits, AppTheme.teal),
                    ]),
                  ),
                  const SizedBox(height: 28),

                  // ── Back button ────────────────────────────────────────
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      height: 54, width: double.infinity,
                      decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))]),
                      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
                        SizedBox(width: 10),
                        Text('Back to Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.3)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }

  Widget _section({required String title, required IconData icon, required Color color, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 34, height: 34,
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 17)),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          ]),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _scheduleRow(IconData icon, String label, String value, Color color) {
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Container(width: 36, height: 36,
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 18)),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textLight, fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary, fontWeight: FontWeight.w600, height: 1.3)),
      ])),
    ]);
  }
}
