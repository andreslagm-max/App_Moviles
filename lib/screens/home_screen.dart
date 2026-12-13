import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/filter_bar.dart';
import '../widgets/loading_view.dart';
import '../widgets/offline_banner.dart';
import '../widgets/task_card.dart';
import '../widgets/task_summary_card.dart';
import '../widgets/user_filter_dropdown.dart';
import 'create_task_screen.dart';
import 'favorites_screen.dart';
import 'task_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(BuildContext context, Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tareas'),
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            icon: const Icon(Icons.refresh),
            onPressed: provider.isLoading ? null : provider.loadTasks,
          ),
          IconButton(
            tooltip: 'Ver favoritos',
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateTaskScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
      body: Column(
        children: [
          if (!provider.isLoading && provider.totalTasksCount > 0)
            TaskSummaryCard(
              total: provider.totalTasksCount,
              completed: provider.completedTasksCount,
              pending: provider.pendingTasksCount,
              progress: provider.completionProgress,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchController,
              onChanged: provider.setQuery,
              decoration: InputDecoration(
                hintText: 'Buscar tarea...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: provider.query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Limpiar búsqueda',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          provider.setQuery('');
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          if (provider.availableUsers.isNotEmpty)
            UserFilterDropdown(
              users: provider.availableUsers,
              selectedUserId: provider.selectedUserId,
              onChanged: provider.setSelectedUser,
            ),
          FilterBar(selected: provider.filter, onChanged: provider.setFilter),
          if (provider.errorMessage != null && provider.totalTasksCount > 0)
            OfflineBanner(
              message:
                  'No se pudo actualizar la lista. Se muestran las tareas '
                  'disponibles en el teléfono.',
              onRetry: provider.loadTasks,
            ),
          Expanded(child: _buildBody(context, provider)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, TaskProvider provider) {
    if (provider.isLoading) {
      return const LoadingView(message: 'Cargando tareas...');
    }

    final hasError = provider.errorMessage != null;

    // Si hay tareas guardadas o ya cargadas, se muestran con un aviso.
    if (hasError && provider.totalTasksCount == 0) {
      return ErrorView(
        message: provider.errorMessage!,
        onRetry: provider.loadTasks,
      );
    }

    final tasks = provider.visibleTasks;
    if (tasks.isEmpty) {
      return const EmptyView(
        message: 'No hay tareas que coincidan con la búsqueda.',
        icon: Icons.search_off,
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadTasks,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return TaskCard(
            task: task,
            isFavorite: provider.isFavorite(task.id),
            userName: provider.userName(task.userId),
            onTap: () => _openDetail(context, task),
            onFavoriteToggle: () => provider.toggleFavorite(task.id),
          );
        },
      ),
    );
  }
}
