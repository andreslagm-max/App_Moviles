import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/offline_banner.dart';
import '../widgets/task_card.dart';
import 'task_detail_screen.dart';

/// Lista de tareas marcadas como favoritas (guardadas en el dispositivo).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          final favorites = provider.favoriteTasks;
          final hidden = provider.hiddenFavoritesCount;
          final hiddenMessage = hidden == 1
              ? 'Hay 1 favorito que no se puede mostrar sin conexión.'
              : 'Hay $hidden favoritos que no se pueden mostrar sin conexión.';

          if (favorites.isEmpty && provider.isLoading) {
            return const LoadingView(message: 'Cargando favoritos...');
          }

          if (favorites.isEmpty && hidden > 0) {
            return ErrorView(
              message: hiddenMessage,
              onRetry: provider.loadTasks,
            );
          }

          if (favorites.isEmpty) {
            return const EmptyView(
              message: 'Aún no tienes tareas favoritas.\n'
                  'Toca el corazón de una tarea para guardarla aquí.',
              icon: Icons.favorite_border,
            );
          }

          return Column(
            children: [
              if (hidden > 0)
                OfflineBanner(
                  message: hiddenMessage,
                  onRetry: provider.loadTasks,
                ),
              Expanded(
                child: ListView.builder(
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final task = favorites[index];
                    return TaskCard(
                      task: task,
                      isFavorite: true,
                      userName: provider.userName(task.userId),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TaskDetailScreen(task: task),
                        ),
                      ),
                      onFavoriteToggle: () => provider.toggleFavorite(task.id),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
