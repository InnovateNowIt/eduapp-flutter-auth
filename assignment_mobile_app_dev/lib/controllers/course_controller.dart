// lib/controllers/course_controller.dart
// Controller layer — keeps all business logic away from UI

import 'package:flutter/foundation.dart';
import '../models/course_model.dart';
import '../services/course_service.dart';
import '../enums/api_state.dart';

class CourseController extends ChangeNotifier {
  final CourseService _service = CourseService();

  ApiState _state = ApiState.idle;
  List<CourseModel> _courses = [];
  String? _error;

  ApiState get state => _state;
  List<CourseModel> get courses => List.unmodifiable(_courses);
  String? get error => _error;
  bool get isLoading => _state.isLoading;

  // ── READ ──────────────────────────────────────────────────────────
  Future<void> loadCourses() async {
    _set(ApiState.loading);
    try {
      _courses = await _service.fetchCourses();
      _set(ApiState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  // ── CREATE (POST) ──────────────────────────────────────────────────
  Future<bool> addCourse(String title, String body) async {
    _set(ApiState.loading);
    try {
      final created = await _service.createCourse(title: title, body: body);
      // JSONPlaceholder always returns id=101. Give it a unique local id.
      final localId = 10000 + _courses.length + 1;
      _courses.insert(0, created.copyWith(id: localId));
      _set(ApiState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ── UPDATE (PUT) ───────────────────────────────────────────────────
  Future<bool> updateCourse(CourseModel updated) async {
    _set(ApiState.loading);
    try {
      // JSONPlaceholder only supports PUT for ids 1-100.
      // For locally added items (id > 100), update only locally.
      if (updated.id <= 100) {
        await _service.updateCourse(updated);
      }
      final idx = _courses.indexWhere((c) => c.id == updated.id);
      if (idx != -1) _courses[idx] = updated;
      _set(ApiState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ── DELETE (DELETE) ────────────────────────────────────────────────
  Future<bool> deleteCourse(int id) async {
    _set(ApiState.loading);
    try {
      // JSONPlaceholder only supports DELETE for ids 1-100.
      if (id <= 100) {
        await _service.deleteCourse(id);
      }
      _courses.removeWhere((c) => c.id == id);
      _set(ApiState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────
  void _set(ApiState s) {
    _state = s;
    _error = null;
    notifyListeners();
  }

  void _setError(String msg) {
    _state = ApiState.error;
    _error = (msg.contains('SocketException') || msg.contains('TimeoutException'))
        ? 'No internet connection. Please check your network.'
        : 'Something went wrong. Please try again.';
    notifyListeners();
  }

  void clearError() {
    if (_state == ApiState.error) _set(ApiState.idle);
  }
}
