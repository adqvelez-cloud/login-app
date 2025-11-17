import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pomodoro_provider.dart';
import 'auth_service.dart';

class PomodoroTimerScreen extends StatefulWidget {
  const PomodoroTimerScreen({super.key});

  @override
  _PomodoroTimerScreenState createState() => _PomodoroTimerScreenState();
}

class _PomodoroTimerScreenState extends State<PomodoroTimerScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    final user = _authService.currentUser;
    if (user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<PomodoroProvider>().loadConfig(user.uid);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PomodoroProvider>(
        builder: (context, pomodoro, child) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.deepPurple, Colors.deepPurpleAccent],
              ),
            ),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Timer Circle
                    Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.1),
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              pomodoro.formattedTime,
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              pomodoro.stateText,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Cycle Info
                    if (pomodoro.state != PomodoroState.idle)
                      Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Text(
                                'Ciclo ${pomodoro.currentCycle}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Ciclos completados: ${pomodoro.totalCycles}',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 40),

                    // Control Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (pomodoro.state == PomodoroState.idle)
                          ElevatedButton.icon(
                            onPressed: () => _showStartSessionDialog(context),
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Iniciar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                          )
                        else ...[
                          ElevatedButton.icon(
                            onPressed: pomodoro.pauseResume,
                            icon: Icon(pomodoro.isRunning ? Icons.pause : Icons.play_arrow),
                            label: Text(pomodoro.isRunning ? 'Pausar' : 'Reanudar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: pomodoro.stop,
                            icon: const Icon(Icons.stop),
                            label: const Text('Detener'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 40),

                    // Quick Actions
                    if (pomodoro.state == PomodoroState.idle)
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Acciones Rápidas',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ActionChip(
                                    label: const Text('25 min'),
                                    onPressed: () => _startCustomPomodoro(25),
                                  ),
                                  ActionChip(
                                    label: const Text('15 min'),
                                    onPressed: () => _startCustomPomodoro(15),
                                  ),
                                  ActionChip(
                                    label: const Text('5 min'),
                                    onPressed: () => _startCustomPomodoro(5),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
    );
  }

  void _startCustomPomodoro(int minutes) {
    _showStartSessionDialog(context, customMinutes: minutes);
  }

  void _showStartSessionDialog(BuildContext context, {int? customMinutes}) {
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController categoryController = TextEditingController();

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

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detalles de la Sesión'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: '¿Qué vas a estudiar?',
                  hintText: 'Ej: Capítulo 5 de álgebra, Repaso de funciones...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: null,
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
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final pomodoro = context.read<PomodoroProvider>();
              if (customMinutes != null) {
                pomodoro.startCustomPomodoro(
                  customMinutes,
                  description: descriptionController.text.isNotEmpty ? descriptionController.text : null,
                  category: categoryController.text.isNotEmpty ? categoryController.text : null,
                );
              } else {
                pomodoro.startPomodoro(
                  description: descriptionController.text.isNotEmpty ? descriptionController.text : null,
                  category: categoryController.text.isNotEmpty ? categoryController.text : null,
                );
              }
              Navigator.of(context).pop();
            },
            child: const Text('Iniciar Sesión'),
          ),
        ],
      ),
    );
  }
}