import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_service.dart';
import 'firestore_service.dart';
import 'models.dart';
import 'pomodoro_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  late TextEditingController _pomodoroController;
  late TextEditingController _shortBreakController;
  late TextEditingController _longBreakController;
  late TextEditingController _cyclesController;

  PomodoroConfig? _config;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _pomodoroController = TextEditingController();
    _shortBreakController = TextEditingController();
    _longBreakController = TextEditingController();
    _cyclesController = TextEditingController();
    _loadConfig();
  }

  @override
  void dispose() {
    _pomodoroController.dispose();
    _shortBreakController.dispose();
    _longBreakController.dispose();
    _cyclesController.dispose();
    super.dispose();
  }

  Future<void> _loadConfig() async {
    final user = _authService.currentUser;
    if (user != null) {
      _config = await _firestoreService.getPomodoroConfig(user.uid);
      if (_config == null) {
        _config = PomodoroConfig(userId: user.uid);
        await _firestoreService.savePomodoroConfig(_config!);
      }
      _updateControllers();
    }
    setState(() {
      _isLoading = false;
    });
  }

  void _updateControllers() {
    if (_config != null) {
      _pomodoroController.text = _config!.pomodoroDuration.toString();
      _shortBreakController.text = _config!.shortBreakDuration.toString();
      _longBreakController.text = _config!.longBreakDuration.toString();
      _cyclesController.text = _config!.cyclesBeforeLongBreak.toString();
    }
  }

  Future<void> _saveConfig() async {
    if (_config == null) return;

    try {
      final newConfig = PomodoroConfig(
        userId: _config!.userId,
        pomodoroDuration: int.tryParse(_pomodoroController.text) ?? 25,
        shortBreakDuration: int.tryParse(_shortBreakController.text) ?? 5,
        longBreakDuration: int.tryParse(_longBreakController.text) ?? 15,
        cyclesBeforeLongBreak: int.tryParse(_cyclesController.text) ?? 4,
      );

      await _firestoreService.savePomodoroConfig(newConfig);
      setState(() {
        _config = newConfig;
      });

      // Update provider
      context.read<PomodoroProvider>().updateConfig(newConfig);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuración guardada')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.deepPurple, Colors.deepPurpleAccent],
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Configuración del Temporizador Pomodoro',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            _buildSettingField(
                              controller: _pomodoroController,
                              label: 'Duración del Pomodoro (minutos)',
                              icon: Icons.timer,
                            ),
                            const SizedBox(height: 16),
                            _buildSettingField(
                              controller: _shortBreakController,
                              label: 'Descanso Corto (minutos)',
                              icon: Icons.coffee,
                            ),
                            const SizedBox(height: 16),
                            _buildSettingField(
                              controller: _longBreakController,
                              label: 'Descanso Largo (minutos)',
                              icon: Icons.free_breakfast,
                            ),
                            const SizedBox(height: 16),
                            _buildSettingField(
                              controller: _cyclesController,
                              label: 'Ciclos antes de descanso largo',
                              icon: Icons.repeat,
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _saveConfig,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepPurple,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Guardar Configuración',
                                  style: TextStyle(fontSize: 16, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Cuenta',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ListTile(
                              leading: const Icon(Icons.email),
                              title: const Text('Correo electrónico'),
                              subtitle: Text(_authService.currentUser?.email ?? 'No disponible'),
                            ),
                            ListTile(
                              leading: const Icon(Icons.verified_user),
                              title: const Text('Verificado'),
                              subtitle: Text(_authService.currentUser?.emailVerified ?? false ? 'Sí' : 'No'),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: () async {
                                  await _authService.signOut();
                                  Navigator.of(context).pushReplacementNamed('/');
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Cerrar Sesión',
                                  style: TextStyle(fontSize: 16, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  Widget _buildSettingField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      keyboardType: TextInputType.number,
    );
  }
}