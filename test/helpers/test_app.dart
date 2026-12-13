import 'dart:convert';

import 'package:gestor_tareas/main.dart';
import 'package:gestor_tareas/providers/task_provider.dart';
import 'package:gestor_tareas/services/api_service.dart';
import 'package:gestor_tareas/services/storage_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// API simulada para las pruebas. Con [online] en false, toda petición falla.
class FakeApi {
  bool online = true;

  late final ApiService service = ApiService(
    client: MockClient((request) async {
      if (!online) throw http.ClientException('Sin conexión');

      final path = request.url.path;
      if (path == '/todos') return _json(_tasks);
      if (path == '/users') return _json(_users);
      return _json(_users.firstWhere((user) => path == '/users/${user['id']}'));
    }),
  );

  static const _users = [
    {'id': 1, 'name': 'Ana Torres'},
    {'id': 2, 'name': 'Luis Vera'},
  ];

  static const _tasks = [
    {
      'id': 1,
      'userId': 1,
      'title': 'Revisión del inventario',
      'completed': false,
    },
    {'id': 2, 'userId': 2, 'title': 'Pagar proveedores', 'completed': true},
  ];

  http.Response _json(Object data) => http.Response.bytes(
    utf8.encode(jsonEncode(data)),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// La app completa, con la API simulada y el almacenamiento de prueba.
Widget buildTestApp(FakeApi api) {
  return MultiProvider(
    providers: [
      Provider<ApiService>.value(value: api.service),
      ChangeNotifierProvider<TaskProvider>(
        create: (_) => TaskProvider(api.service, StorageService())..init(),
      ),
    ],
    child: const TaskApp(),
  );
}

/// Texto que guarda la app cuando hay una tarea creada en el teléfono.
String savedTask({
  int id = 1765000000000,
  String title = 'Tarea del teléfono',
}) {
  return jsonEncode([
    {'id': id, 'userId': 1, 'title': title, 'completed': false},
  ]);
}
