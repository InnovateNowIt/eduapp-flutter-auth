// lib/models/user_model.dart
import '../enums/app_enums.dart';

class UserModel {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final Gender gender;

  UserModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.gender,
  });

  String get fullName => '$firstName $lastName';
  String get initials {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$f$l';
  }
}
