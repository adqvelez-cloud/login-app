import 'package:cloud_firestore/cloud_firestore.dart';

class StudySession {
  final String id;
  final String userId;
  final String? userEmail; // Added for readability in Firestore
  final String? userDisplayName; // Added for readability in Firestore
  final DateTime date;
  final int studyDuration; // in minutes
  final int completedCycles;
  final int breakDuration; // in minutes
  final int pausesCount;
  final DateTime? startTime;
  final DateTime? endTime;
  final String? taskName; // optional association with task
  final String? description; // Description of what was studied
  final String? category; // Category like "Math", "Programming", "Reading", etc.

  StudySession({
    required this.id,
    required this.userId,
    this.userEmail,
    this.userDisplayName,
    required this.date,
    required this.studyDuration,
    required this.completedCycles,
    required this.breakDuration,
    required this.pausesCount,
    this.startTime,
    this.endTime,
    this.taskName,
    this.description,
    this.category,
  });

  factory StudySession.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return StudySession(
      id: doc.id,
      userId: data['userId'] ?? '',
      userEmail: data['userEmail'],
      userDisplayName: data['userDisplayName'],
      date: (data['date'] as Timestamp).toDate(),
      studyDuration: data['studyDuration'] ?? 0,
      completedCycles: data['completedCycles'] ?? 0,
      breakDuration: data['breakDuration'] ?? 0,
      pausesCount: data['pausesCount'] ?? 0,
      startTime: data['startTime'] != null ? (data['startTime'] as Timestamp).toDate() : null,
      endTime: data['endTime'] != null ? (data['endTime'] as Timestamp).toDate() : null,
      taskName: data['taskName'],
      description: data['description'],
      category: data['category'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'userDisplayName': userDisplayName,
      'date': Timestamp.fromDate(date),
      'studyDuration': studyDuration,
      'completedCycles': completedCycles,
      'breakDuration': breakDuration,
      'pausesCount': pausesCount,
      'startTime': startTime != null ? Timestamp.fromDate(startTime!) : null,
      'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
      'taskName': taskName,
      'description': description,
      'category': category,
    };
  }
}

class PomodoroConfig {
  final String userId;
  final String? userEmail; // Added for readability in Firestore
  final String? userDisplayName; // Added for readability in Firestore
  final int pomodoroDuration; // in minutes
  final int shortBreakDuration; // in minutes
  final int longBreakDuration; // in minutes
  final int cyclesBeforeLongBreak;

  PomodoroConfig({
    required this.userId,
    this.userEmail,
    this.userDisplayName,
    this.pomodoroDuration = 25,
    this.shortBreakDuration = 5,
    this.longBreakDuration = 15,
    this.cyclesBeforeLongBreak = 4,
  });

  factory PomodoroConfig.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return PomodoroConfig(
      userId: doc.id,
      userEmail: data['userEmail'],
      userDisplayName: data['userDisplayName'],
      pomodoroDuration: data['pomodoroDuration'] ?? 25,
      shortBreakDuration: data['shortBreakDuration'] ?? 5,
      longBreakDuration: data['longBreakDuration'] ?? 15,
      cyclesBeforeLongBreak: data['cyclesBeforeLongBreak'] ?? 4,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userEmail': userEmail,
      'userDisplayName': userDisplayName,
      'pomodoroDuration': pomodoroDuration,
      'shortBreakDuration': shortBreakDuration,
      'longBreakDuration': longBreakDuration,
      'cyclesBeforeLongBreak': cyclesBeforeLongBreak,
    };
  }
}

class UserStats {
  final String userId;
  final String? userEmail; // Added for readability in Firestore
  final String? userDisplayName; // Added for readability in Firestore
  final int totalStudyTime; // in minutes
  final int totalCycles;
  final int totalSessions;
  final double dailyAverage; // in minutes
  final DateTime lastUpdated;

  UserStats({
    required this.userId,
    this.userEmail,
    this.userDisplayName,
    this.totalStudyTime = 0,
    this.totalCycles = 0,
    this.totalSessions = 0,
    this.dailyAverage = 0,
    required this.lastUpdated,
  });

  factory UserStats.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return UserStats(
      userId: doc.id,
      userEmail: data['userEmail'],
      userDisplayName: data['userDisplayName'],
      totalStudyTime: data['totalStudyTime'] ?? 0,
      totalCycles: data['totalCycles'] ?? 0,
      totalSessions: data['totalSessions'] ?? 0,
      dailyAverage: (data['dailyAverage'] ?? 0).toDouble(),
      lastUpdated: (data['lastUpdated'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userEmail': userEmail,
      'userDisplayName': userDisplayName,
      'totalStudyTime': totalStudyTime,
      'totalCycles': totalCycles,
      'totalSessions': totalSessions,
      'dailyAverage': dailyAverage,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }
}

class Task {
  final String id;
  final String userId;
  final String? userEmail; // Added for readability in Firestore
  final String? userDisplayName; // Added for readability in Firestore
  final String name;
  final String? description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? completedAt;

  Task({
    required this.id,
    required this.userId,
    this.userEmail,
    this.userDisplayName,
    required this.name,
    this.description,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
  });

  factory Task.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Task(
      id: doc.id,
      userId: data['userId'] ?? '',
      userEmail: data['userEmail'],
      userDisplayName: data['userDisplayName'],
      name: data['name'] ?? '',
      description: data['description'],
      isCompleted: data['isCompleted'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      completedAt: data['completedAt'] != null ? (data['completedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'userDisplayName': userDisplayName,
      'name': name,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }
}