import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'auth_service.dart';
import 'firestore_service.dart';
import 'models.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  List<StudySession> _sessions = [];
  bool _isLoading = true;
  DateTime _selectedDate = DateTime.now();
  String _filter = 'all'; // all, today, week, month

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() {
      _isLoading = true;
    });

    final user = _authService.currentUser;
    if (user != null) {
      List<StudySession> sessions = [];

      if (_filter == 'today') {
        sessions = await _firestoreService.getStudySessionsForDate(user.uid, _selectedDate);
      } else {
        // For other filters, get all and filter locally
        final stream = _firestoreService.getStudySessions(user.uid);
        sessions = await stream.first;
      }

      // Apply additional filtering
      if (_filter == 'week') {
        final weekStart = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
        final weekEnd = weekStart.add(const Duration(days: 6));
        sessions = sessions.where((session) =>
          session.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
          session.date.isBefore(weekEnd.add(const Duration(days: 1)))
        ).toList();
      } else if (_filter == 'month') {
        sessions = sessions.where((session) =>
          session.date.year == _selectedDate.year &&
          session.date.month == _selectedDate.month
        ).toList();
      }

      sessions.sort((a, b) => b.date.compareTo(a.date));

      setState(() {
        _sessions = sessions;
        _isLoading = false;
      });
    }
  }

  void _changeFilter(String filter) {
    setState(() {
      _filter = filter;
    });
    _loadSessions();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadSessions();
    }
  }

  Future<void> _deleteSession(StudySession session) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Sesión'),
        content: const Text('¿Estás seguro de que quieres eliminar esta sesión? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firestoreService.deleteSession(session.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sesión eliminada')),
        );
        _loadSessions(); // Recargar la lista
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar: $e')),
        );
      }
    }
  }

  Future<void> _editSession(StudySession session) async {
    final TextEditingController descriptionController = TextEditingController(text: session.description ?? '');
    final TextEditingController categoryController = TextEditingController(text: session.category ?? '');

    // Categorías predefinidas comunes
    final List<String> predefinedCategories = [
      'Matemáticas',
      'Programación',
      'Inglés',
      'Ciencias',
      'Historia',
      'Lectura',
      'Estudio General',
      'Proyecto',
      'Examen',
      'Tarea',
    ];

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Sesión'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText: '¿Qué estudiaste en esta sesión?',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: categoryController.text.isNotEmpty ? categoryController.text : null,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                hint: const Text('Selecciona una categoría'),
                items: predefinedCategories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  categoryController.text = value ?? '';
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: 'O escribe tu propia categoría',
                  hintText: 'Ej: Física Cuántica, Literatura Española...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (result == true) {
      try {
        final updatedSession = StudySession(
          id: session.id,
          userId: session.userId,
          userEmail: session.userEmail,
          userDisplayName: session.userDisplayName,
          date: session.date,
          studyDuration: session.studyDuration,
          completedCycles: session.completedCycles,
          breakDuration: session.breakDuration,
          pausesCount: session.pausesCount,
          startTime: session.startTime,
          endTime: session.endTime,
          taskName: session.taskName,
          description: descriptionController.text.isNotEmpty ? descriptionController.text : null,
          category: categoryController.text.isNotEmpty ? categoryController.text : null,
        );

        await _firestoreService.updateSession(updatedSession);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sesión actualizada')),
        );
        _loadSessions(); // Recargar la lista
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Estudio'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.deepPurple, Colors.deepPurpleAccent],
          ),
        ),
        child: Column(
          children: [
            // Filter buttons
            Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildFilterChip('Todo', 'all'),
                      _buildFilterChip('Hoy', 'today'),
                      _buildFilterChip('Semana', 'week'),
                      _buildFilterChip('Mes', 'month'),
                    ],
                  ),
                  if (_filter != 'all')
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: ElevatedButton.icon(
                        onPressed: _selectDate,
                        icon: const Icon(Icons.calendar_today),
                        label: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Stats summary
            if (!_isLoading && _sessions.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStat('Sesiones', _sessions.length.toString()),
                        _buildStat('Tiempo Total', '${_calculateTotalTime()} min'),
                        _buildStat('Ciclos', _calculateTotalCycles().toString()),
                        _buildStat('Promedio', '${_calculateAverageTime().toStringAsFixed(1)} min'),
                      ],
                    ),
                  ),
                ),
              ),

            // Sessions list
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _sessions.isEmpty
                      ? const Center(
                          child: Text(
                            'No hay sesiones registradas',
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: _sessions.length,
                          itemBuilder: (context, index) {
                            final session = _sessions[index];
                            return Card(
                              elevation: 4,
                              margin: const EdgeInsets.only(bottom: 12.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Header with date and menu
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.access_time,
                                              size: 20,
                                              color: Colors.blue,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              DateFormat('dd/MM/yyyy HH:mm').format(session.date),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (value) {
                                            if (value == 'edit') {
                                              _editSession(session);
                                            } else if (value == 'delete') {
                                              _deleteSession(session);
                                            }
                                          },
                                          itemBuilder: (context) => [
                                            const PopupMenuItem<String>(
                                              value: 'edit',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.edit, color: Colors.blue),
                                                  SizedBox(width: 8),
                                                  Text('Editar'),
                                                ],
                                              ),
                                            ),
                                            const PopupMenuItem<String>(
                                              value: 'delete',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.delete, color: Colors.red),
                                                  SizedBox(width: 8),
                                                  Text('Eliminar'),
                                                ],
                                              ),
                                            ),
                                          ],
                                          icon: const Icon(
                                            Icons.more_vert,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    // Session details in a grid
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildSessionDetail(
                                            icon: Icons.timer,
                                            label: 'Estudio',
                                            value: '${session.studyDuration} min',
                                            color: Colors.blue,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildSessionDetail(
                                            icon: Icons.repeat,
                                            label: 'Ciclos',
                                            value: '${session.completedCycles}',
                                            color: Colors.green,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildSessionDetail(
                                            icon: Icons.coffee,
                                            label: 'Descanso',
                                            value: '${session.breakDuration} min',
                                            color: Colors.orange,
                                          ),
                                        ),
                                      ],
                                    ),

                                    // Additional info
                                    if (session.description != null || session.category != null ||
                                        session.pausesCount > 0 || session.taskName != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 12.0),
                                        child: Wrap(
                                          spacing: 16.0,
                                          runSpacing: 8.0,
                                          children: [
                                            if (session.description != null)
                                              Chip(
                                                avatar: const Icon(Icons.description, size: 16),
                                                label: Text(session.description!, maxLines: 1, overflow: TextOverflow.ellipsis),
                                                backgroundColor: Colors.blue.withValues(alpha: 0.2),
                                              ),
                                            if (session.category != null)
                                              Chip(
                                                avatar: const Icon(Icons.category, size: 16),
                                                label: Text(session.category!),
                                                backgroundColor: Colors.green.withValues(alpha: 0.2),
                                              ),
                                            if (session.pausesCount > 0)
                                              Chip(
                                                avatar: const Icon(Icons.pause, size: 16),
                                                label: Text('${session.pausesCount} pausas'),
                                                backgroundColor: Colors.amber.withValues(alpha: 0.2),
                                              ),
                                            if (session.taskName != null)
                                              Chip(
                                                avatar: const Icon(Icons.task, size: 16),
                                                label: Text(session.taskName!),
                                                backgroundColor: Colors.purple.withValues(alpha: 0.2),
                                              ),
                                          ],
                                        ),
                                      ),

                                    // Completion indicator
                                    Container(
                                      margin: const EdgeInsets.only(top: 12.0),
                                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                                      decoration: BoxDecoration(
                                        color: Colors.green.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'Sesión completada',
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String filter) {
    final isSelected = _filter == filter;
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.deepPurple : Colors.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) => _changeFilter(filter),
      backgroundColor: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.2),
      selectedColor: Colors.white,
      checkmarkColor: Colors.deepPurple,
      side: BorderSide(
        color: isSelected ? Colors.deepPurple : Colors.white.withValues(alpha: 0.5),
        width: isSelected ? 2 : 1,
      ),
      elevation: isSelected ? 4 : 0,
      shadowColor: isSelected ? Colors.deepPurple.withValues(alpha: 0.3) : null,
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  int _calculateTotalTime() {
    return _sessions.fold(0, (sum, session) => sum + session.studyDuration);
  }

  int _calculateTotalCycles() {
    return _sessions.fold(0, (sum, session) => sum + session.completedCycles);
  }

  double _calculateAverageTime() {
    if (_sessions.isEmpty) return 0;
    return _calculateTotalTime() / _sessions.length;
  }

  Widget _buildSessionDetail({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}