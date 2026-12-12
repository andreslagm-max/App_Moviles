import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_tareas/providers/task_provider.dart';
import 'package:gestor_tareas/services/api_service.dart';
import 'package:gestor_tareas/services/storage_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _todos() => http.Response(
  jsonEncode([
    {'id': 1, 'userId': 1, 'title': 'delectus aut autem', 'completed': false},
  ]),
  200,
);

void main() {
  test('loadTasks carga las tareas y los nombres de los usuarios', () async {
    final client = MockClient((request) async {
      if (request.url.path == '/users') {
        return http.Response(
          jsonEncode([
            {'id': 1, 'name': 'Leanne Graham'},
          ]),
          200,
        );
      }
      return _todos();
    });
    final provider = TaskProvider(ApiService(client: client), StorageService());

    await provider.loadTasks();

    expect(provider.allTasks, hasLength(1));
    expect(provider.userName(1), 'Leanne Graham');
    expect(provider.userName(99), isNull);
  });

  test('si /users falla, la lista se carga igual sin nombres', () async {
    final client = MockClient((request) async {
      if (request.url.path == '/users') return http.Response('', 500);
      return _todos();
    });
    final provider = TaskProvider(ApiService(client: client), StorageService());

    await provider.loadTasks();

    expect(provider.allTasks, hasLength(1));
    expect(provider.errorMessage, isNull);
    expect(provider.userName(1), isNull);
  });

  test('setSelectedUser filtra las tareas por usuario asignado', () async {
    final client = MockClient((request) async {
      if (request.url.path == '/users') {
        return http.Response(
          jsonEncode([
            {'id': 1, 'name': 'Leanne Graham'},
            {'id': 2, 'name': 'Ervin Howell'},
          ]),
          200,
        );
      }
      return http.Response(
        jsonEncode([
          {'id': 1, 'userId': 1, 'title': 'Tarea A', 'completed': true},
          {'id': 2, 'userId': 2, 'title': 'Tarea B', 'completed': false},
          {'id': 3, 'userId': 1, 'title': 'Tarea C', 'completed': false},
        ]),
        200,
      );
    });
    final provider = TaskProvider(ApiService(client: client), StorageService());

    await provider.loadTasks();
    expect(provider.visibleTasks, hasLength(3));

    provider.setSelectedUser(1);
    expect(provider.visibleTasks, hasLength(2));
    expect(provider.visibleTasks.every((t) => t.userId == 1), isTrue);

    provider.setSelectedUser(null);
    expect(provider.visibleTasks, hasLength(3));
  });

  test('calcula correctamente las estadisticas y porcentaje de progreso', () async {
    final client = MockClient((request) async {
      if (request.url.path == '/users') return http.Response('[]', 200);
      return http.Response(
        jsonEncode([
          {'id': 1, 'userId': 1, 'title': 'T1', 'completed': true},
          {'id': 2, 'userId': 1, 'title': 'T2', 'completed': true},
          {'id': 3, 'userId': 2, 'title': 'T3', 'completed': false},
          {'id': 4, 'userId': 2, 'title': 'T4', 'completed': false},
        ]),
        200,
      );
    });
    final provider = TaskProvider(ApiService(client: client), StorageService());

    await provider.loadTasks();

    expect(provider.totalTasksCount, 4);
    expect(provider.completedTasksCount, 2);
    expect(provider.pendingTasksCount, 2);
    expect(provider.completionProgress, 0.5);
  });
}
