import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;
  String? get currentUserEmail => _auth.currentUser?.email;
  String? get currentUserDisplayName => _auth.currentUser?.displayName;

  // Study Sessions
  Future<void> saveStudySession(StudySession session) async {
    // Create a new session with user info for readability
    final sessionWithUserInfo = StudySession(
      id: session.id,
      userId: session.userId,
      userEmail: currentUserEmail,
      userDisplayName: currentUserDisplayName,
      date: session.date,
      studyDuration: session.studyDuration,
      completedCycles: session.completedCycles,
      breakDuration: session.breakDuration,
      pausesCount: session.pausesCount,
      startTime: session.startTime,
      endTime: session.endTime,
      taskName: session.taskName,
    );
    await _db.collection('study_sessions').doc(session.id).set(sessionWithUserInfo.toFirestore());
  }

  Stream<List<StudySession>> getStudySessions(String userId) {
    return _db
        .collection('study_sessions')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => StudySession.fromFirestore(doc)).toList());
  }

  Future<List<StudySession>> getStudySessionsForDate(String userId, DateTime date) async {
    DateTime start = DateTime(date.year, date.month, date.day);
    DateTime end = start.add(const Duration(days: 1));

    QuerySnapshot snapshot = await _db
        .collection('study_sessions')
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .get();

    return snapshot.docs.map((doc) => StudySession.fromFirestore(doc)).toList();
  }

  // Pomodoro Config
  Future<void> savePomodoroConfig(PomodoroConfig config) async {
    // Create a new config with user info for readability
    final configWithUserInfo = PomodoroConfig(
      userId: config.userId,
      userEmail: currentUserEmail,
      userDisplayName: currentUserDisplayName,
      pomodoroDuration: config.pomodoroDuration,
      shortBreakDuration: config.shortBreakDuration,
      longBreakDuration: config.longBreakDuration,
      cyclesBeforeLongBreak: config.cyclesBeforeLongBreak,
    );
    await _db.collection('pomodoro_configs').doc(config.userId).set(configWithUserInfo.toFirestore());
  }

  Future<PomodoroConfig?> getPomodoroConfig(String userId) async {
    DocumentSnapshot doc = await _db.collection('pomodoro_configs').doc(userId).get();
    if (doc.exists) {
      return PomodoroConfig.fromFirestore(doc);
    }
    return null;
  }

  // User Stats
  Future<void> updateUserStats(UserStats stats) async {
    // Create stats with user info for readability
    final statsWithUserInfo = UserStats(
      userId: stats.userId,
      userEmail: currentUserEmail,
      userDisplayName: currentUserDisplayName,
      totalStudyTime: stats.totalStudyTime,
      totalCycles: stats.totalCycles,
      totalSessions: stats.totalSessions,
      dailyAverage: stats.dailyAverage,
      lastUpdated: stats.lastUpdated,
    );
    await _db.collection('user_stats').doc(stats.userId).set(statsWithUserInfo.toFirestore());
  }

  Future<UserStats?> getUserStats(String userId) async {
    DocumentSnapshot doc = await _db.collection('user_stats').doc(userId).get();
    if (doc.exists) {
      return UserStats.fromFirestore(doc);
    }
    return null;
  }

  Future<UserStats> calculateAndUpdateUserStats(String userId) async {
    QuerySnapshot sessionsSnapshot = await _db
        .collection('study_sessions')
        .where('userId', isEqualTo: userId)
        .get();

    List<StudySession> sessions = sessionsSnapshot.docs
        .map((doc) => StudySession.fromFirestore(doc))
        .toList();

    int totalStudyTime = sessions.fold(0, (total, session) => total + session.studyDuration);
    int totalCycles = sessions.fold(0, (total, session) => total + session.completedCycles);
    int totalSessions = sessions.length;

    // Calculate daily average (simplified - last 30 days)
    DateTime thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    List<StudySession> recentSessions = sessions
        .where((session) => session.date.isAfter(thirtyDaysAgo))
        .toList();

    double dailyAverage = recentSessions.isNotEmpty
        ? recentSessions.fold(0, (total, session) => total + session.studyDuration) / 30.0
        : 0;

    UserStats stats = UserStats(
      userId: userId,
      totalStudyTime: totalStudyTime,
      totalCycles: totalCycles,
      totalSessions: totalSessions,
      dailyAverage: dailyAverage,
      lastUpdated: DateTime.now(),
    );

    await updateUserStats(stats);
    return stats;
  }

  // Tasks
  Future<void> saveTask(Task task) async {
    // Create a new task with user info for readability
    final taskWithUserInfo = Task(
      id: task.id,
      userId: task.userId,
      userEmail: currentUserEmail,
      userDisplayName: currentUserDisplayName,
      name: task.name,
      description: task.description,
      isCompleted: task.isCompleted,
      createdAt: task.createdAt,
      completedAt: task.completedAt,
    );
    await _db.collection('tasks').doc(task.id).set(taskWithUserInfo.toFirestore());
  }

  // Update Session
  Future<void> updateSession(StudySession session) async {
    await _db.collection('study_sessions').doc(session.id).update(session.toFirestore());
  }

  // Delete Session
  Future<void> deleteSession(String sessionId) async {
    await _db.collection('study_sessions').doc(sessionId).delete();
  }

  Future<void> updateTask(Task task) async {
    // Create an updated task with user info for readability
    final taskWithUserInfo = Task(
      id: task.id,
      userId: task.userId,
      userEmail: currentUserEmail,
      userDisplayName: currentUserDisplayName,
      name: task.name,
      description: task.description,
      isCompleted: task.isCompleted,
      createdAt: task.createdAt,
      completedAt: task.completedAt,
    );
    await _db.collection('tasks').doc(task.id).update(taskWithUserInfo.toFirestore());
  }

  Future<void> deleteTask(String taskId) async {
    await _db.collection('tasks').doc(taskId).delete();
  }

  Stream<List<Task>> getTasks(String userId) {
    return _db
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Task.fromFirestore(doc)).toList());
  }

  // Weekly/Monthly stats
  Future<Map<String, dynamic>> getWeeklyStats(String userId, DateTime weekStart) async {
    DateTime weekEnd = weekStart.add(const Duration(days: 7));

    QuerySnapshot snapshot = await _db
        .collection('study_sessions')
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(weekStart))
        .where('date', isLessThan: Timestamp.fromDate(weekEnd))
        .get();

    List<StudySession> sessions = snapshot.docs
        .map((doc) => StudySession.fromFirestore(doc))
        .toList();

    int totalTime = sessions.fold(0, (total, session) => total + session.studyDuration);
    int totalCycles = sessions.fold(0, (total, session) => total + session.completedCycles);

    return {
      'totalTime': totalTime,
      'totalCycles': totalCycles,
      'sessionsCount': sessions.length,
      'averagePerDay': totalTime / 7.0,
    };
  }

  Future<Map<String, dynamic>> getMonthlyStats(String userId, int year, int month) async {
    DateTime monthStart = DateTime(year, month, 1);
    DateTime monthEnd = DateTime(year, month + 1, 1);

    QuerySnapshot snapshot = await _db
        .collection('study_sessions')
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(monthStart))
        .where('date', isLessThan: Timestamp.fromDate(monthEnd))
        .get();

    List<StudySession> sessions = snapshot.docs
        .map((doc) => StudySession.fromFirestore(doc))
        .toList();

    int totalTime = sessions.fold(0, (total, session) => total + session.studyDuration);
    int totalCycles = sessions.fold(0, (total, session) => total + session.completedCycles);
    int daysInMonth = DateTime(year, month + 1, 0).day;

    return {
      'totalTime': totalTime,
      'totalCycles': totalCycles,
      'sessionsCount': sessions.length,
      'averagePerDay': totalTime / daysInMonth,
    };
  }
}