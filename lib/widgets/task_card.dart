import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

/// Tarjeta reutilizable para mostrar una tarea en cualquier lista.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  final Task task;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    final statusColor = task.completed ? Colors.green : Colors.orange;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          task.completed ? Icons.check_circle : Icons.radio_button_unchecked,
          color: statusColor,
        ),
        title: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          'Usuario #${task.userId} · '
          '${task.completed ? 'Completada' : 'Pendiente'}',
        ),
        trailing: IconButton(
          tooltip: isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : null,
          ),
          onPressed: onFavoriteToggle,
        ),
      ),
    );
  }
}
