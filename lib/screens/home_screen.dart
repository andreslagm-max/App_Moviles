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
  final _refreshKey = GlobalKey<RefreshIndicatorState>();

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
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tareas'),
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            icon: const Icon(Icons.refresh),
            onPressed: provider.isLoading
                ? null
                : () => _refreshKey.currentState?.show(),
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
      // Con el teclado abierto el botón taparía los resultados.
      floatingActionButton: isKeyboardOpen
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateTaskScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Nueva tarea'),
            ),
      body: RefreshIndicator(
        key: _refreshKey,
        onRefresh: provider.loadTasks,
        // El encabezado se desplaza junto con la lista para que las tareas se
        // vean también con el teléfono en horizontal o con el teclado abierto.
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(provider)),
            _buildTasks(context, provider),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(TaskProvider provider) {
    return Column(
      children: [
        if (!provider.isFirstLoad && provider.totalTasksCount > 0)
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
      ],
    );
  }

  Widget _buildTasks(BuildContext context, TaskProvider provider) {
    if (provider.isFirstLoad) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: LoadingView(message: 'Cargando tareas...'),
      );
    }

    final hasError = provider.errorMessage != null;

    // Si hay tareas guardadas o ya cargadas, se muestran con un aviso.
    if (hasError && provider.totalTasksCount == 0) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorView(
          message: provider.errorMessage!,
          onRetry: provider.loadTasks,
        ),
      );
    }

    final tasks = provider.visibleTasks;
    if (tasks.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyView(
          message: 'No hay tareas que coincidan con la búsqueda.',
          icon: Icons.search_off,
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 80),
      sliver: SliverList.builder(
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
