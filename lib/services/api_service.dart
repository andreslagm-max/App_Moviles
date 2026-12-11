import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/task.dart';
import '../models/user.dart';

/// Error controlado cuando la API responde con un código distinto de 200.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Consume la API REST pública de JSONPlaceholder.
class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Task>> fetchTasks() async {
    final response =
        await _client.get(Uri.parse('$_baseUrl/todos')).timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiException('Error ${response.statusCode} al cargar las tareas');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Task.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Lista de los 10 usuarios de JSONPlaceholder, para elegir por nombre.
  Future<List<User>> fetchUsers() async {
    final response =
        await _client.get(Uri.parse('$_baseUrl/users')).timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiException('Error ${response.statusCode} al cargar los usuarios');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => User.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<User> fetchUser(int id) async {
    final response =
        await _client.get(Uri.parse('$_baseUrl/users/$id')).timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiException('Error ${response.statusCode} al cargar el usuario');
    }

    return User.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
