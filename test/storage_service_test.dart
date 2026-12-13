import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_tareas/models/task.dart';
import 'package:gestor_tareas/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final storage = StorageService();

  test('guarda y recupera favoritos, filtro y tareas creadas', () async {
    SharedPreferences.setMockInitialValues({});
    const task = Task(
      id: 500,
      userId: 2,
      title: 'Revisar inventario',
      completed: true,
    );

    await storage.saveFavorites({1, 500});
    await storage.saveFilter('pending');
    await storage.saveLocalTasks([task]);

    expect(await storage.loadFavorites(), {1, 500});
    expect(await storage.loadFilter(), 'pending');

    final tasks = await storage.loadLocalTasks();
    expect(tasks.single.title, 'Revisar inventario');
    expect(tasks.single.completed, isTrue);
  });

  test('si los datos guardados están dañados no lanza un error', () async {
    SharedPreferences.setMockInitialValues({
      'local_tasks': '{texto dañado',
      'favorite_ids': ['1', 'abc'],
    });

    expect(await storage.loadLocalTasks(), isEmpty);
    expect(await storage.loadFavorites(), {1});
  });
}
