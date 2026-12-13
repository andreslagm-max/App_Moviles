import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../models/user.dart';
import '../providers/task_provider.dart';
import '../services/api_service.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/user_info_card.dart';
import 'create_task_screen.dart';

/// Recibe la tarea seleccionada por constructor y consulta su usuario.
/// Las tareas creadas en el teléfono también se pueden completar, editar y
/// borrar; las de la API son de solo lectura.
class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.task});

  final Task task;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Future<User> _userFuture;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  /// La tarea puede cambiar al editarla, por eso se busca la versión actual.
  Task _currentTask(TaskProvider provider) =>
      provider.findTask(widget.task.id) ?? widget.task;

  void _loadUser() {
    final task = _currentTask(context.read<TaskProvider>());
    _userFuture = context.read<ApiService>().fetchUser(task.userId);
  }

  void _retry() {
    setState(_loadUser);
  }

  Future<void> _edit(Task task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CreateTaskScreen(task: task)),
    );
    if (!mounted) return;

    final updated = _currentTask(context.read<TaskProvider>());
    if (updated.userId != task.userId) setState(_loadUser);
  }

  Future<void> _delete(Task task) async {
    final provider = context.read<TaskProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Borrar esta tarea?'),
        content: const Text(
          'Se quitará de este teléfono y no se podrá recuperar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await provider.deleteTask(task.id);
    messenger.showSnackBar(const SnackBar(content: Text('Tarea borrada')));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final task = _currentTask(provider);
    final isFavorite = provider.isFavorite(task.id);
    final isLocal = provider.isLocalTask(task.id);

    return Scaffold(
      appBar: AppBar(
        // El ID de una tarea creada en el teléfono es un número muy largo.
        title: Text(isLocal ? 'Mi tarea' : 'Tarea #${task.id}'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () => provider.toggleFavorite(task.id),
          ),
          if (isLocal) ...[
            IconButton(
              tooltip: 'Editar tarea',
              icon: const Icon(Icons.edit),
              onPressed: () => _edit(task),
            ),
            IconButton(
              tooltip: 'Borrar tarea',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(task),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(task.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              avatar: Icon(
                task.completed ? Icons.check_circle : Icons.pending_actions,
                color: task.completed ? Colors.green : Colors.orange,
              ),
              label: Text(task.completed ? 'Completada' : 'Pendiente'),
            ),
          ),
          if (isLocal) ...[
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => provider.updateTask(
                task.copyWith(completed: !task.completed),
              ),
              icon: Icon(task.completed ? Icons.undo : Icons.check),
              label: Text(
                task.completed
                    ? 'Marcar como pendiente'
                    : 'Marcar como completada',
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'Usuario asignado',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FutureBuilder<User>(
            future: _userFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 160,
                  child: LoadingView(message: 'Cargando usuario...'),
                );
              }
              if (snapshot.hasError) {
                return ErrorView(
                  message: 'No se pudo cargar el usuario asignado.',
                  onRetry: _retry,
                );
              }
              return UserInfoCard(user: snapshot.data!);
            },
          ),
        ],
      ),
    );
  }
}
