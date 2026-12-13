import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../models/task_filter.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../utils/search_text.dart';

/// Estado compartido de la app: tareas, favoritos, búsqueda y filtro.
/// Las pantallas lo leen con context.watch / Consumer y lo modifican
/// con context.read, sin pasar setState de una pantalla a otra.
class TaskProvider extends ChangeNotifier {
  TaskProvider(this._api, this._storage);

  final ApiService _api;
  final StorageService _storage;

  List<Task> _apiTasks = [];
  List<Task> _localTasks = [];
  Set<int> _favoriteIds = {};
  Map<int, String> _userNames = {};

  /// Empieza en true para no mostrar "No hay tareas" antes de la primera carga.
  bool _isLoading = true;
  String? _errorMessage;
  String _query = '';
  TaskFilter _filter = TaskFilter.all;
  int? _selectedUserId;

  bool get isLoading => _isLoading;

  /// Carga en la que aún no hay tareas de la API para mostrar.
  bool get isFirstLoad => _isLoading && _apiTasks.isEmpty;
  String? get errorMessage => _errorMessage;
  String get query => _query;
  TaskFilter get filter => _filter;
  int? get selectedUserId => _selectedUserId;
  Map<int, String> get availableUsers => Map.unmodifiable(_userNames);

  /// Las tareas creadas en el formulario aparecen primero.
  List<Task> get allTasks => [..._localTasks, ..._apiTasks];

  int get totalTasksCount => allTasks.length;

  int get completedTasksCount =>
      allTasks.where((task) => task.completed).length;

  int get pendingTasksCount => totalTasksCount - completedTasksCount;

  double get completionProgress =>
      totalTasksCount == 0 ? 0.0 : completedTasksCount / totalTasksCount;

  List<Task> get visibleTasks {
    final text = normalizeForSearch(_query);
    return allTasks
        .where((task) => _matchesFilter(task))
        .where((task) => _selectedUserId == null || task.userId == _selectedUserId)
        .where((task) => normalizeForSearch(task.title).contains(text))
        .toList();
  }

  List<Task> get favoriteTasks =>
      allTasks.where((task) => _favoriteIds.contains(task.id)).toList();

  /// Solo las tareas creadas en el teléfono se pueden cambiar o borrar.
  bool isLocalTask(int taskId) => _localTasks.any((task) => task.id == taskId);

  /// Versión actual de una tarea; null si ya no existe.
  Task? findTask(int taskId) {
    for (final task in allTasks) {
      if (task.id == taskId) return task;
    }
    return null;
  }

  /// Favoritos de la API que no se pueden mostrar porque falló la carga.
  int get hiddenFavoritesCount =>
      _errorMessage == null ? 0 : _favoriteIds.length - favoriteTasks.length;

  bool isFavorite(int taskId) => _favoriteIds.contains(taskId);

  /// Nombre del usuario para mostrar en las tarjetas; null si aún no se cargó.
  String? userName(int userId) => _userNames[userId];

  /// Carga primero lo guardado en el dispositivo y luego la API.
  Future<void> init() async {
    _favoriteIds = await _storage.loadFavorites();
    _localTasks = await _storage.loadLocalTasks();

    final savedFilter = await _storage.loadFilter();
    _filter = TaskFilter.values.firstWhere(
      (f) => f.name == savedFilter,
      orElse: () => TaskFilter.all,
    );

    await loadTasks();
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Los nombres se piden en paralelo con las tareas.
    final namesFuture = _loadUserNames();

    try {
      _apiTasks = await _api.fetchTasks();
    } catch (e) {
      debugPrint('Error al cargar tareas: $e');
      _errorMessage =
          'No se pudieron cargar las tareas. Revisa tu conexión e inténtalo de nuevo.';
    }

    await namesFuture;
    _isLoading = false;
    notifyListeners();
  }

  /// Si falla, las tarjetas muestran "Usuario #id" y la lista sigue funcionando.
  Future<void> _loadUserNames() async {
    if (_userNames.isNotEmpty) return;

    try {
      final users = await _api.fetchUsers();
      _userNames = {for (final user in users) user.id: user.name};
    } catch (e) {
      debugPrint('Error al cargar nombres de usuario: $e');
    }
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setSelectedUser(int? userId) {
    _selectedUserId = userId;
    notifyListeners();
  }

  Future<void> setFilter(TaskFilter value) async {
    _filter = value;
    notifyListeners();
    await _storage.saveFilter(value.name);
  }

  Future<void> toggleFavorite(int taskId) async {
    if (_favoriteIds.contains(taskId)) {
      _favoriteIds.remove(taskId);
    } else {
      _favoriteIds.add(taskId);
    }
    notifyListeners();
    await _storage.saveFavorites(_favoriteIds);
  }

  Future<void> addTask({required String title, required int userId}) async {
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch,
      userId: userId,
      title: title,
      completed: false,
    );
    _localTasks = [task, ..._localTasks];
    notifyListeners();
    await _storage.saveLocalTasks(_localTasks);
  }

  /// Reemplaza una tarea creada en el teléfono por su versión modificada.
  Future<void> updateTask(Task updated) async {
    _localTasks = [
      for (final task in _localTasks) task.id == updated.id ? updated : task,
    ];
    notifyListeners();
    await _storage.saveLocalTasks(_localTasks);
  }

  /// Borra una tarea creada en el teléfono y la quita de favoritos.
  Future<void> deleteTask(int taskId) async {
    _localTasks = _localTasks.where((task) => task.id != taskId).toList();
    _favoriteIds.remove(taskId);
    notifyListeners();
    await _storage.saveLocalTasks(_localTasks);
    await _storage.saveFavorites(_favoriteIds);
  }

  bool _matchesFilter(Task task) {
    switch (_filter) {
      case TaskFilter.all:
        return true;
      case TaskFilter.pending:
        return !task.completed;
      case TaskFilter.completed:
        return task.completed;
    }
  }
}
