// lib/models/subject_model.dart

import '../enums/app_enums.dart';

class SubjectModel {
  final String id;
  final String name;
  final String description;
  final String instructor;
  final String schedule;
  final String room;
  final String credits;
  final SubjectCategory category;
  final String emoji;

  SubjectModel({
    required this.id,
    required this.name,
    required this.description,
    required this.instructor,
    required this.schedule,
    required this.room,
    required this.credits,
    required this.category,
    required this.emoji,
  });

  static List<SubjectModel> get sampleSubjects => [
        SubjectModel(
          id: '1',
          name: 'Mobile App Development',
          description:
              'This course covers the fundamentals of mobile application development using Flutter framework. Students will learn Dart programming, UI design principles, state management, API integration, and deployment. By the end of this course, students will be able to build cross-platform mobile applications for both Android and iOS platforms from scratch.',
          instructor: 'Dr. Ahmed Raza',
          schedule: 'Monday & Wednesday — 9:00 AM to 10:30 AM',
          room: 'CS Lab 3 — Block B',
          credits: '3 Credit Hours',
          category: SubjectCategory.mobileApp,
          emoji: '📱',
        ),
        SubjectModel(
          id: '2',
          name: 'Software Re-engineering',
          description:
              'Software Re-engineering focuses on the processes involved in revamping and improving existing software systems. Topics include reverse engineering, restructuring, re-documentation, forward engineering, and software maintenance strategies. Students will learn how to analyze legacy code and apply modern techniques to improve system quality and maintainability.',
          instructor: 'Prof. Sana Malik',
          schedule: 'Tuesday & Thursday — 11:00 AM to 12:30 PM',
          room: 'Room 204 — Academic Block',
          credits: '3 Credit Hours',
          category: SubjectCategory.softwareEngineering,
          emoji: '🔧',
        ),
        SubjectModel(
          id: '3',
          name: 'Management Information Systems',
          description:
              'MIS explores how organizations use information systems and technology to achieve their objectives. This course covers system analysis & design, database management, decision support systems, enterprise resource planning (ERP), and the strategic role of IT in business. Students gain both technical and managerial perspectives on information systems.',
          instructor: 'Dr. Farrukh Hussain',
          schedule: 'Friday — 2:00 PM to 5:00 PM',
          room: 'Seminar Hall 1 — Main Block',
          credits: '3 Credit Hours',
          category: SubjectCategory.management,
          emoji: '📊',
        ),
      ];
}
