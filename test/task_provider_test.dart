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
}
