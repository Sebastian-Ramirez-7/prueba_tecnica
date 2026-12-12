import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/user.dart';

class UserRepositoryException implements Exception {
  const UserRepositoryException(this.message);

  /// Mensaje listo para mostrarse al usuario.
  final String message;

  @override
  String toString() => 'UserRepositoryException: $message';
}

class UserRepository {
  UserRepository(this._client, {this.timeout = const Duration(seconds: 10)});

  static final _usersUrl = Uri.parse('https://jsonplaceholder.typicode.com/users');

  final http.Client _client;
  final Duration timeout;

  Future<List<User>> fetchUsers() async {
    final http.Response response;
    try {
      response = await _client.get(_usersUrl).timeout(timeout);
    } on TimeoutException {
      throw const UserRepositoryException(
        'El servidor tardó demasiado en responder.',
      );
    } on SocketException {
      throw const UserRepositoryException(
        'Sin conexión a internet. Revisa tu red e intenta de nuevo.',
      );
    } on http.ClientException {
      throw const UserRepositoryException('No se pudo conectar con el servidor.');
    }

    if (response.statusCode != 200) {
      throw UserRepositoryException(
        'El servidor respondió con un error (${response.statusCode}).',
      );
    }

    try {
      final body = jsonDecode(response.body);
      if (body is! List) {
        throw const FormatException('Se esperaba una lista de usuarios');
      }
      return [
        for (final item in body)
          if (item is Map<String, dynamic>)
            User.fromJson(item)
          else
            throw const FormatException('Elemento de usuario inválido'),
      ];
    } on FormatException {
      throw const UserRepositoryException(
        'La respuesta del servidor no tiene el formato esperado.',
      );
    }
  }
}
