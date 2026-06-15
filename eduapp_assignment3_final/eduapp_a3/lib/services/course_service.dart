// lib/services/course_service.dart
// ─────────────────────────────────────────────────────────────────────────────
// API SERVICE — handles ONLY HTTP requests.
// No business logic, no caching decisions, no UI knowledge.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/course_model.dart';

class CourseService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 10);

  // ── GET all ──────────────────────────────────────────────────────
  Future<List<CourseModel>> fetchCourses() async {
    final response = await http
        .get(Uri.parse('$_baseUrl/posts'))
        .timeout(_timeout);
    _checkStatus(response);
    final List<dynamic> data = jsonDecode(response.body);
    return data.take(15).map((j) => CourseModel.fromJson(j)).toList();
  }

  // ── POST ──────────────────────────────────────────────────────────
  Future<CourseModel> createCourse({
    required String title,
    required String body,
  }) async {
    final response = await http
        .post(
          Uri.parse('$_baseUrl/posts'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode({'userId': 1, 'title': title, 'body': body}),
        )
        .timeout(_timeout);
    _checkStatus(response);
    return CourseModel.fromJson(jsonDecode(response.body));
  }

  // ── PUT ───────────────────────────────────────────────────────────
  Future<CourseModel> updateCourse(CourseModel course) async {
    final response = await http
        .put(
          Uri.parse('$_baseUrl/posts/${course.id}'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(course.toJson()),
        )
        .timeout(_timeout);
    _checkStatus(response);
    return CourseModel.fromJson(jsonDecode(response.body));
  }

  // ── DELETE ────────────────────────────────────────────────────────
  Future<void> deleteCourse(int id) async {
    final response = await http
        .delete(Uri.parse('$_baseUrl/posts/$id'))
        .timeout(_timeout);
    _checkStatus(response);
  }

  // ── Status check ─────────────────────────────────────────────────
  void _checkStatus(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'API error ${response.statusCode}: ${response.reasonPhrase}',
      );
    }
  }
}
