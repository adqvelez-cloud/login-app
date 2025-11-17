import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'models.dart';
import 'firestore_service.dart';

enum PomodoroState { idle, studying, shortBreak, longBreak, paused }

class PomodoroProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  PomodoroState _state = PomodoroState.idle;
  int _remainingSeconds = 0;
  int _currentCycle = 0;
  int _totalCycles = 0;
  Timer? _timer;
  PomodoroConfig? _config;
  DateTime? _sessionStartTime;
  int _studyTimeToday = 0;
  int _pausesCount = 0;
  String? _selectedTaskId;
  String? _sessionDescription;
  String? _sessionCategory;

  // Getters
  PomodoroState get state => _state;
  int get remainingSeconds => _remainingSeconds;
  int get currentCycle => _currentCycle;
  int get totalCycles => _totalCycles;
  PomodoroConfig? get config => _config;
  bool get isRunning => _timer != null && _timer!.isActive;
  String get formattedTime {
    int minutes = _remainingSeconds ~/ 60;
    int seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get stateText {
    switch (_state) {
      case PomodoroState.studying:
        return 'Estudiando';
      case PomodoroState.shortBreak:
        return 'Descanso Corto';
      case PomodoroState.longBreak:
        return 'Descanso Largo';
      case PomodoroState.paused:
        return 'Pausado';
      default:
        return 'Listo';
    }
  }

  PomodoroProvider() {
    _initializeNotifications();
  }

  void _initializeNotifications() {
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: androidSettings);
    _notifications.initialize(settings);
  }

  Future<void> loadConfig(String userId) async {
    _config = await _firestoreService.getPomodoroConfig(userId);
    if (_config == null) {
      _config = PomodoroConfig(userId: userId);
      await _firestoreService.savePomodoroConfig(_config!);
    }
    notifyListeners();
  }

  void updateConfig(PomodoroConfig newConfig) {
    _config = newConfig;
    notifyListeners();
  }

  void startPomodoro({String? taskId, String? description, String? category}) {
    if (_config == null) return;

    _selectedTaskId = taskId;
    _sessionDescription = description;
    _sessionCategory = category;
    _state = PomodoroState.studying;
    _remainingSeconds = _config!.pomodoroDuration * 60;
    _sessionStartTime = DateTime.now();
    _currentCycle = 1;
    _pausesCount = 0;
    _startTimer();
    notifyListeners();
  }

  void startCustomPomodoro(int minutes, {String? taskId, String? description, String? category}) {
    if (_config == null) return;

    _selectedTaskId = taskId;
    _sessionDescription = description;
    _sessionCategory = category;
    _state = PomodoroState.studying;
    _remainingSeconds = minutes * 60;
    _sessionStartTime = DateTime.now();
    _currentCycle = 1;
    _pausesCount = 0;
    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _onTimerComplete();
      }
    });
  }

  void _onTimerComplete() {
    _timer?.cancel();
    _showNotification();

    if (_state == PomodoroState.studying) {
      _totalCycles++;
      _studyTimeToday += _config!.pomodoroDuration;

      if (_currentCycle % _config!.cyclesBeforeLongBreak == 0) {
        _state = PomodoroState.longBreak;
        _remainingSeconds = _config!.longBreakDuration * 60;
      } else {
        _state = PomodoroState.shortBreak;
        _remainingSeconds = _config!.shortBreakDuration * 60;
      }
    } else {
      // Break completed, start next study session
      _currentCycle++;
      _state = PomodoroState.studying;
      _remainingSeconds = _config!.pomodoroDuration * 60;
    }

    _startTimer();
    notifyListeners();
  }

  void pauseResume() {
    if (_state == PomodoroState.idle) return;

    if (isRunning) {
      _timer?.cancel();
      _state = PomodoroState.paused;
      _pausesCount++;
    } else {
      _state = _remainingSeconds > (_config?.pomodoroDuration ?? 25) * 60
          ? PomodoroState.studying
          : PomodoroState.shortBreak;
      _startTimer();
    }
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    _saveSession();
    _reset();
    notifyListeners();
  }

  void _saveSession() async {
    if (_sessionStartTime == null || _config == null) return;

    String userId = _config!.userId;
    StudySession session = StudySession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      date: DateTime.now(),
      studyDuration: _studyTimeToday,
      completedCycles: _totalCycles,
      breakDuration: (_totalCycles - 1) * _config!.shortBreakDuration +
                     ((_currentCycle - 1) ~/ _config!.cyclesBeforeLongBreak) * _config!.longBreakDuration,
      pausesCount: _pausesCount,
      startTime: _sessionStartTime,
      endTime: DateTime.now(),
      taskName: _selectedTaskId,
      description: _sessionDescription,
      category: _sessionCategory,
    );

    await _firestoreService.saveStudySession(session);
    await _firestoreService.calculateAndUpdateUserStats(userId);
  }

  void _reset() {
    _state = PomodoroState.idle;
    _remainingSeconds = 0;
    _currentCycle = 0;
    _totalCycles = 0;
    _sessionStartTime = null;
    _studyTimeToday = 0;
    _pausesCount = 0;
    _selectedTaskId = null;
    _sessionDescription = null;
    _sessionCategory = null;
  }

  void _showNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'pomodoro_channel',
      'Pomodoro Timer',
      channelDescription: 'Notifications for Pomodoro timer',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    String title = _state == PomodoroState.studying ? '¡Tiempo de descanso!' : '¡Hora de estudiar!';
    String body = _state == PomodoroState.studying
        ? 'Has completado un ciclo de estudio. Toma un descanso.'
        : 'Tu descanso ha terminado. ¡Vuelve a estudiar!';

    await _notifications.show(0, title, body, details);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}