import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/task.dart';
import '../models/user.dart';

/// Error controlado cuando falla la comunicación o respuesta de la API.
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
    final data = await _getJson(
      Uri.parse('$_baseUrl/todos'),
      resourceName: 'las tareas',
    );

    if (data is! List<dynamic>) {
      throw const ApiException('Formato inesperado al cargar las tareas');
    }

    return data
        .map((item) => Task.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Lista de los 10 usuarios de JSONPlaceholder, para elegir por nombre.
  Future<List<User>> fetchUsers() async {
    final data = await _getJson(
      Uri.parse('$_baseUrl/users'),
      resourceName: 'los usuarios',
    );

    if (data is! List<dynamic>) {
      throw const ApiException('Formato inesperado al cargar los usuarios');
    }

    return data
        .map((item) => User.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<User> fetchUser(int id) async {
    final data = await _getJson(
      Uri.parse('$_baseUrl/users/$id'),
      resourceName: 'el usuario',
    );

    if (data is! Map<String, dynamic>) {
      throw const ApiException('Formato inesperado al cargar el usuario');
    }

    return User.fromJson(data);
  }

  Future<dynamic> _getJson(Uri uri, {required String resourceName}) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Error ${response.statusCode} al cargar $resourceName',
        );
      }

      return jsonDecode(response.body);
    } on SocketException {
      throw ApiException(
        'Sin conexión a internet al cargar $resourceName. Verifica tu red.',
      );
    } on TimeoutException {
      throw ApiException(
        'Tiempo de espera agotado al cargar $resourceName. Intenta de nuevo.',
      );
    } on FormatException {
      throw ApiException(
        'Respuesta inválida del servidor al cargar $resourceName.',
      );
    }
  }
}
