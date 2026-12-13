import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../models/user.dart';
import '../providers/task_provider.dart';
import '../services/api_service.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

/// Formulario con validación para crear una tarea local o editar una existente.
/// El usuario asignado se elige por nombre de la lista de GET /users.
class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key, this.task});

  /// Tarea que se edita; si es null, el formulario crea una nueva.
  final Task? task;

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  late Future<List<User>> _usersFuture;
  int? _selectedUserId;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.task?.title ?? '';
    _selectedUserId = widget.task?.userId;
    _loadUsers();
  }

  void _loadUsers() {
    _usersFuture = context.read<ApiService>().fetchUsers();
  }

  void _retry() {
    setState(_loadUsers);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  String? _validateTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'El título es obligatorio';
    if (text.length < 5) return 'El título debe tener al menos 5 caracteres';
    if (text.length > 100) return 'El título no puede superar 100 caracteres';
    return null;
  }

  String? _validateUser(int? value) {
    if (value == null) return 'Selecciona el usuario asignado';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final provider = context.read<TaskProvider>();
    final title = _titleController.text.trim();
    final userId = _selectedUserId!;

    if (_isEditing) {
      await provider.updateTask(
        widget.task!.copyWith(title: title, userId: userId),
      );
    } else {
      await provider.addTask(title: title, userId: userId);
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Tarea actualizada correctamente'
              : 'Tarea creada correctamente',
        ),
      ),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar tarea' : 'Nueva tarea')),
      body: Form(
        key: _formKey,
        child: FutureBuilder<List<User>>(
          future: _usersFuture,
          builder: (context, snapshot) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _titleController,
                  validator: _validateTitle,
                  // Si hay un error, desaparece en cuanto se corrige el título.
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Título de la tarea',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                _buildUserField(snapshot),
                const SizedBox(height: 24),
                FilledButton.icon(
                  // Solo se puede guardar cuando ya se cargaron los usuarios.
                  onPressed: snapshot.hasData ? _save : null,
                  icon: const Icon(Icons.save),
                  label: Text(_isEditing ? 'Guardar cambios' : 'Guardar tarea'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildUserField(AsyncSnapshot<List<User>> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const SizedBox(
        height: 120,
        child: LoadingView(message: 'Cargando usuarios...'),
      );
    }

    if (snapshot.hasError) {
      return ErrorView(
        message: 'No se pudieron cargar los usuarios.',
        onRetry: _retry,
      );
    }

    final users = snapshot.data!;
    return DropdownButtonFormField<int>(
      initialValue: _selectedUserId,
      validator: _validateUser,
      // El error desaparece en cuanto se elige un usuario.
      autovalidateMode: AutovalidateMode.onUserInteraction,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Usuario asignado',
        prefixIcon: Icon(Icons.person),
        border: OutlineInputBorder(),
      ),
      items: [
        for (final user in users)
          DropdownMenuItem<int>(
            value: user.id,
            child: Text(user.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (value) => setState(() => _selectedUserId = value),
    );
  }
}
