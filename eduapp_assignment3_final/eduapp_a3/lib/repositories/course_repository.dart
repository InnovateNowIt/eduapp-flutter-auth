// lib/repositories/course_repository.dart
// ─────────────────────────────────────────────────────────────────────────────
// REPOSITORY PATTERN — decides between API and local storage.
// This is the single source of truth for course data.
//
// Data flow:
//   UI → CourseController (Provider) → CourseRepository → CourseService / LocalStorageService
// ─────────────────────────────────────────────────────────────────────────────

import '../models/course_model.dart';
import '../services/course_service.dart';
import '../services/local_storage_service.dart';
import '../services/connectivity_service.dart';

/// Result wrapper so the controller knows whether data came from API or cache.
class FetchResult {
  final List<CourseModel> courses;
  final bool fromCache;

  const FetchResult({required this.courses, required this.fromCache});
}

class CourseRepository {
  final CourseService _api;
  final LocalStorageService _local;
  final ConnectivityService _connectivity;

  CourseRepository({
    CourseService? apiService,
    LocalStorageService? localService,
    ConnectivityService? connectivityService,
  })  : _api = apiService ?? CourseService(),
        _local = localService ?? LocalStorageService(),
        _connectivity = connectivityService ?? ConnectivityService();

  // ── READ — offline-first strategy ────────────────────────────────
  /// Tries the API first.
  /// On network failure, falls back to local cache.
  /// Always syncs the cache after a successful API fetch.
  Future<FetchResult> getCourses() async {
    final online = await _connectivity.isOnline();

    if (online) {
      try {
        final courses = await _api.fetchCourses();
        // Sync local cache with fresh API data
        await _local.saveAllCourses(courses);
        return FetchResult(courses: courses, fromCache: false);
      } catch (_) {
        // API reachable but failed — fall through to cache
      }
    }

    // Offline or API failed — load from cache
    final cached = _local.getAllCourses();
    return FetchResult(courses: cached, fromCache: true);
  }

  // ── CREATE ────────────────────────────────────────────────────────
  /// Creates via API, then saves to local cache.
  /// Throws if offline (optimistic create could be added here in a future iteration).
  Future<CourseModel> createCourse({
    required String title,
    required String body,
    required int localFallbackId,
  }) async {
    final online = await _connectivity.isOnline();
    if (!online) throw Exception('offline');

    final created = await _api.createCourse(title: title, body: body);
    // JSONPlaceholder always returns id=101; give it a unique local id
    final withLocalId = created.copyWith(id: localFallbackId);
    await _local.saveCourse(withLocalId);
    return withLocalId;
  }

  // ── UPDATE ────────────────────────────────────────────────────────
  Future<void> updateCourse(CourseModel course) async {
    final online = await _connectivity.isOnline();
    // Optimistic: update cache immediately
    await _local.saveCourse(course);
    // Only send to API when online and id is within API range
    if (online && course.id <= 100) {
      try {
        await _api.updateCourse(course);
      } catch (_) {
        // If API fails, local cache already reflects the update.
        // Caller can handle rollback via the optimistic pattern.
        rethrow;
      }
    }
  }

  // ── DELETE ────────────────────────────────────────────────────────
  Future<void> deleteCourse(int id) async {
    // Optimistic: remove from cache immediately
    await _local.deleteCourse(id);
    final online = await _connectivity.isOnline();
    if (online && id <= 100) {
      try {
        await _api.deleteCourse(id);
      } catch (_) {
        // API failed — rollback is handled in the controller
        rethrow;
      }
    }
  }

  // ── Cache helpers ─────────────────────────────────────────────────
  bool get hasCachedData => _local.hasCache;

  List<CourseModel> getCachedCourses() => _local.getAllCourses();

  Future<void> saveToCache(CourseModel course) => _local.saveCourse(course);
}
