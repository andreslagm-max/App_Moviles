import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../models/user.dart';
import '../providers/task_provider.dart';
import '../services/api_service.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/user_info_card.dart';

/// Recibe la tarea seleccionada por constructor y consulta su usuario.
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

  void _loadUser() {
    _userFuture = context.read<ApiService>().fetchUser(widget.task.userId);
  }

  void _retry() {
    setState(_loadUser);
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final provider = context.watch<TaskProvider>();
    final isFavorite = provider.isFavorite(task.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('Tarea #${task.id}'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () => provider.toggleFavorite(task.id),
          ),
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
