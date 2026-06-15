// lib/controllers/course_controller.dart
// ─────────────────────────────────────────────────────────────────────────────
// STATE MANAGEMENT — Provider (ChangeNotifier)
// Manages: loading, success, error, offlineSuccess, empty states.
// Implements optimistic UI updates with rollback on failure.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import '../models/course_model.dart';
import '../repositories/course_repository.dart';
import '../enums/api_state.dart';

class CourseController extends ChangeNotifier {
  final CourseRepository _repo;

  CourseController({CourseRepository? repository})
      : _repo = repository ?? CourseRepository();

  // ── State ─────────────────────────────────────────────────────────
  ApiState _state = ApiState.idle;
  List<CourseModel> _courses = [];
  String? _error;
  bool _isOffline = false;
  String _searchQuery = '';

  // ── Getters ───────────────────────────────────────────────────────
  ApiState get state => _state;
  String? get error => _error;
  bool get isLoading => _state.isLoading;
  bool get isOffline => _isOffline;
  String get searchQuery => _searchQuery;

  /// All courses (unfiltered) — used for count display
  List<CourseModel> get allCourses => List.unmodifiable(_courses);

  /// Filtered courses — what the UI actually shows
  List<CourseModel> get courses {
    if (_searchQuery.isEmpty) return List.unmodifiable(_courses);
    final q = _searchQuery.toLowerCase();
    return _courses
        .where((c) =>
            c.title.toLowerCase().contains(q) ||
            c.body.toLowerCase().contains(q) ||
            c.id.toString().contains(q))
        .toList();
  }

  // ── SEARCH / FILTER ───────────────────────────────────────────────
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  // ── READ (with offline fallback) ──────────────────────────────────
  Future<void> loadCourses() async {
    _set(ApiState.loading);
    try {
      final result = await _repo.getCourses();
      _courses = result.courses;
      _isOffline = result.fromCache;
      _set(result.fromCache ? ApiState.offlineSuccess : ApiState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  // ── PULL-TO-REFRESH ───────────────────────────────────────────────
  Future<void> refresh() => loadCourses();

  // ── CREATE — optimistic ───────────────────────────────────────────
  Future<bool> addCourse(String title, String body) async {
    final localId = 10000 + _courses.length + 1;

    // Optimistic: add to list immediately
    final optimistic = CourseModel(
      id: localId,
      userId: 1,
      title: title,
      body: body,
    );
    _courses.insert(0, optimistic);
    notifyListeners();

    try {
      final created = await _repo.createCourse(
        title: title,
        body: body,
        localFallbackId: localId,
      );
      // Replace the optimistic entry with the confirmed one
      final idx = _courses.indexWhere((c) => c.id == localId);
      if (idx != -1) _courses[idx] = created;
      _set(ApiState.success);
      return true;
    } catch (e) {
      if (e.toString().contains('offline')) {
        // Keep optimistic entry — it's saved locally already
        _isOffline = true;
        await _repo.saveToCache(optimistic);
        _set(ApiState.offlineSuccess);
        return true;
      }
      // Rollback on real error
      _courses.removeWhere((c) => c.id == localId);
      _setError(e.toString());
      return false;
    }
  }

  // ── UPDATE — optimistic ───────────────────────────────────────────
  Future<bool> updateCourse(CourseModel updated) async {
    final idx = _courses.indexWhere((c) => c.id == updated.id);
    if (idx == -1) return false;

    final original = _courses[idx];

    // Optimistic: update immediately
    _courses[idx] = updated;
    notifyListeners();

    try {
      await _repo.updateCourse(updated);
      _set(ApiState.success);
      return true;
    } catch (e) {
      // Rollback on API failure
      _courses[idx] = original;
      _setError(e.toString());
      return false;
    }
  }

  // ── DELETE — optimistic ───────────────────────────────────────────
  Future<bool> deleteCourse(int id) async {
    final idx = _courses.indexWhere((c) => c.id == id);
    if (idx == -1) return false;

    final backup = _courses[idx];

    // Optimistic: remove immediately
    _courses.removeAt(idx);
    notifyListeners();

    try {
      await _repo.deleteCourse(id);
      _set(ApiState.success);
      return true;
    } catch (e) {
      // Rollback: re-insert at original position
      _courses.insert(idx, backup);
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
    _error = (msg.contains('SocketException') ||
            msg.contains('TimeoutException') ||
            msg.contains('offline'))
        ? 'No internet connection. Showing cached data.'
        : 'Something went wrong. Please try again.';
    notifyListeners();
  }

  void clearError() {
    if (_state == ApiState.error) _set(ApiState.idle);
  }
}
