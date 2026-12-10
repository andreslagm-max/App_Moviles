import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';

/// Formulario para crear una tarea local con validación.
class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _userIdController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _userIdController.dispose();
    super.dispose();
  }

  String? _validateTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'El título es obligatorio';
    if (text.length < 5) return 'El título debe tener al menos 5 caracteres';
    if (text.length > 100) return 'El título no puede superar 100 caracteres';
    return null;
  }

  String? _validateUserId(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'El ID de usuario es obligatorio';
    final id = int.tryParse(text);
    if (id == null || id < 1 || id > 10) {
      return 'Ingresa un número entre 1 y 10';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    await context.read<TaskProvider>().addTask(
          title: _titleController.text.trim(),
          userId: int.parse(_userIdController.text.trim()),
        );

    messenger.showSnackBar(
      const SnackBar(content: Text('Tarea creada correctamente')),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva tarea')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              validator: _validateTitle,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Título de la tarea',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _userIdController,
              validator: _validateUserId,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'ID del usuario asignado (1 a 10)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Guardar tarea'),
            ),
          ],
        ),
      ),
    );
  }
}
