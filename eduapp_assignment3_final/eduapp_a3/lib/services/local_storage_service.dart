// lib/services/local_storage_service.dart
// ─────────────────────────────────────────────────────────────────────────────
// LOCAL STORAGE SERVICE — wraps Hive for course persistence.
// Provides simple CRUD-style access to the local cache.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:hive_flutter/hive_flutter.dart';
import '../models/course_model.dart';

class LocalStorageService {
  static const String _boxName = 'courses';

  // ── Open / init ───────────────────────────────────────────────────
  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(CourseModelAdapter());
    }
    await Hive.openBox<CourseModel>(_boxName);
  }

  Box<CourseModel> get _box => Hive.box<CourseModel>(_boxName);

  // ── Read all ──────────────────────────────────────────────────────
  List<CourseModel> getAllCourses() {
    return _box.values.toList();
  }

  // ── Write all (full replace on sync) ─────────────────────────────
  Future<void> saveAllCourses(List<CourseModel> courses) async {
    await _box.clear();
    final Map<int, CourseModel> map = {
      for (final c in courses) c.id: c,
    };
    await _box.putAll(map);
  }

  // ── Single upsert ─────────────────────────────────────────────────
  Future<void> saveCourse(CourseModel course) async {
    await _box.put(course.id, course);
  }

  // ── Single delete ─────────────────────────────────────────────────
  Future<void> deleteCourse(int id) async {
    await _box.delete(id);
  }

  // ── Check if cache exists ─────────────────────────────────────────
  bool get hasCache => _box.isNotEmpty;
}
