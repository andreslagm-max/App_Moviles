import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../models/task_filter.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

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
  bool _isLoading = false;
  String? _errorMessage;
  String _query = '';
  TaskFilter _filter = TaskFilter.all;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get query => _query;
  TaskFilter get filter => _filter;

  /// Las tareas creadas en el formulario aparecen primero.
  List<Task> get allTasks => [..._localTasks, ..._apiTasks];

  List<Task> get visibleTasks {
    final text = _query.toLowerCase();
    return allTasks
        .where((task) => _matchesFilter(task))
        .where((task) => task.title.toLowerCase().contains(text))
        .toList();
  }

  List<Task> get favoriteTasks =>
      allTasks.where((task) => _favoriteIds.contains(task.id)).toList();

  bool isFavorite(int taskId) => _favoriteIds.contains(taskId);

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

    try {
      _apiTasks = await _api.fetchTasks();
    } catch (e) {
      debugPrint('Error al cargar tareas: $e');
      _errorMessage =
          'No se pudieron cargar las tareas. Revisa tu conexión e inténtalo de nuevo.';
    }

    _isLoading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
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
