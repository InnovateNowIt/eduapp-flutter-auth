// lib/screens/courses/course_form_screen.dart
// Used for both Add (POST) and Edit (PUT) operations

import 'package:flutter/material.dart';
import '../../controllers/course_controller.dart';
import '../../models/course_model.dart';
import '../../utils/app_theme.dart';

class CourseFormScreen extends StatefulWidget {
  final CourseController controller;
  final CourseModel? existing; // null = Add mode, non-null = Edit mode

  const CourseFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  bool _formValid = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _bodyCtrl  = TextEditingController(text: widget.existing?.body  ?? '');
    _titleCtrl.addListener(_check);
    _bodyCtrl.addListener(_check);
    _check();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _check() {
    setState(() {
      _formValid = _titleCtrl.text.trim().length >= 3 &&
          _bodyCtrl.text.trim().length >= 5;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    bool success;
    if (_isEdit) {
      final updated = widget.existing!.copyWith(
        title: _titleCtrl.text.trim(),
        body: _bodyCtrl.text.trim(),
      );
      success = await widget.controller.updateCourse(updated);
    } else {
      success = await widget.controller.addCourse(
        _titleCtrl.text.trim(),
        _bodyCtrl.text.trim(),
      );
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(success
          ? (_isEdit ? 'Course updated successfully!' : 'Course added successfully!')
          : (widget.controller.error ?? 'Operation failed.')),
      backgroundColor: success ? AppTheme.successColor : AppTheme.errorColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));

    if (success && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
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
                  Positioned(top: -30, right: -30,
                    child: Container(width: 130, height: 130,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.highlight.withOpacity(0.2)))),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: (_isEdit ? AppTheme.highlight : AppTheme.accent).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(_isEdit ? 'PUT Request' : 'POST Request',
                              style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(height: 6),
                          Text(_isEdit ? 'Edit Course' : 'Add New Course',
                            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  // API info badge
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.accent.withOpacity(0.2)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.api_rounded, color: AppTheme.accent, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            _isEdit
                              ? 'PUT /posts/${widget.existing?.id}'
                              : 'POST /posts',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.accent),
                          ),
                          const Text('jsonplaceholder.typicode.com',
                            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                        ]),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 22),

                  // Title field
                  const Text('Course Title',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _titleCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'e.g. Advanced Flutter Development',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Title is required';
                      if (v.trim().length < 3) return 'Title must be at least 3 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // Body / description field
                  const Text('Description',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _bodyCtrl,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Write a brief description of the course…',
                      prefixIcon: Icon(Icons.description_rounded),
                      alignLabelWithHint: true,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Description is required';
                      if (v.trim().length < 5) return 'Description must be at least 5 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),

                  // Submit button
                  AnimatedBuilder(
                    animation: widget.controller,
                    builder: (_, __) {
                      final loading = widget.controller.isLoading;
                      return GestureDetector(
                        onTap: (_formValid && !loading) ? _submit : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: _formValid && !loading
                                ? (_isEdit ? AppTheme.highlightGradient : AppTheme.accentGradient)
                                : null,
                            color: _formValid && !loading ? null : AppTheme.textLight.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: loading
                              ? const SizedBox(width: 22, height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                              : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Icon(_isEdit ? Icons.save_rounded : Icons.add_circle_rounded,
                                    color: _formValid ? Colors.white : AppTheme.textLight,
                                    size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    _isEdit ? 'Update Course' : 'Add Course',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: _formValid ? Colors.white : AppTheme.textLight,
                                    ),
                                  ),
                                ]),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      _formValid ? 'Ready to submit' : 'Fill in all fields to enable',
                      style: TextStyle(
                        fontSize: 12,
                        color: _formValid ? AppTheme.successColor : AppTheme.textLight,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
