import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:user_directory/data/user_repository.dart';

const _usersJson = '''
[
  {"id": 1, "name": "Leanne Graham", "email": "a@a.com", "company": {"name": "Acme"}},
  {"id": 2, "name": "Ervin Howell", "email": "b@b.com"}
]
''';

UserRepository _repo(MockClientHandler handler) =>
    UserRepository(MockClient(handler), timeout: const Duration(milliseconds: 50));

Matcher _failsWith(String text) => throwsA(
      isA<UserRepositoryException>().having((e) => e.message, 'message', contains(text)),
    );

void main() {
  test('regresa la lista de usuarios cuando la respuesta es 200', () async {
    final repo = _repo((_) async => http.Response(_usersJson, 200));

    final users = await repo.fetchUsers();

    expect(users, hasLength(2));
    expect(users.first.companyName, 'Acme');
    expect(users.last.companyName, '');
  });

  test('un status distinto de 200 es error', () {
    final repo = _repo((_) async => http.Response('oops', 500));

    expect(repo.fetchUsers(), _failsWith('500'));
  });

  test('JSON inválido es error de formato', () {
    final repo = _repo((_) async => http.Response('<html>', 200));

    expect(repo.fetchUsers(), _failsWith('formato'));
  });

  test('un objeto en lugar de lista es error de formato', () {
    final repo = _repo((_) async => http.Response('{"id": 1}', 200));

    expect(repo.fetchUsers(), _failsWith('formato'));
  });

  test('sin conexión', () {
    final repo = _repo((_) => throw const SocketException('Failed host lookup'));

    expect(repo.fetchUsers(), _failsWith('Sin conexión'));
  });

  test('timeout', () {
    final repo = _repo((_) => Completer<http.Response>().future);

    expect(repo.fetchUsers(), _failsWith('tardó'));
  });
}
