import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_tareas/services/api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('fetchUsers devuelve la lista de usuarios de /users', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/users');
      return http.Response(
        jsonEncode([
          {'id': 1, 'name': 'Leanne Graham', 'username': 'Bret'},
          {'id': 2, 'name': 'Ervin Howell', 'username': 'Antonette'},
        ]),
        200,
      );
    });

    final users = await ApiService(client: client).fetchUsers();

    expect(users.map((u) => u.name), ['Leanne Graham', 'Ervin Howell']);
    expect(users.last.id, 2);
  });

  test('fetchUsers lanza ApiException si la API no responde 200', () async {
    final client = MockClient((_) async => http.Response('', 500));

    expect(
      ApiService(client: client).fetchUsers(),
      throwsA(isA<ApiException>()),
    );
  });
}
