import 'package:flutter_test/flutter_test.dart';
import 'package:user_directory/models/user.dart';

void main() {
  group('User.fromJson', () {
    test('lee los campos de la API', () {
      final user = User.fromJson({
        'id': 1,
        'name': 'Leanne Graham',
        'username': 'Bret',
        'email': 'Sincere@april.biz',
        'phone': '1-770-736-8031 x56442',
        'website': 'hildegard.org',
        'address': {
          'street': 'Kulas Light',
          'suite': 'Apt. 556',
          'city': 'Gwenborough',
          'zipcode': '92998-3874',
        },
        'company': {'name': 'Romaguera-Crona'},
      });

      expect(user.id, 1);
      expect(user.name, 'Leanne Graham');
      expect(user.email, 'Sincere@april.biz');
      expect(user.phone, '1-770-736-8031 x56442');
      expect(user.companyName, 'Romaguera-Crona');
      expect(user.username, 'Bret');
      expect(
        user.address?.formatted,
        'Kulas Light, Apt. 556, Gwenborough 92998-3874',
      );
    });

    test('no truena si faltan company, address u otros textos', () {
      final user = User.fromJson({'id': 2, 'name': 'Ervin Howell'});

      expect(user.name, 'Ervin Howell');
      expect(user.email, '');
      expect(user.companyName, '');
      expect(user.address, isNull);
    });

    test('ignora tipos inesperados en campos de texto', () {
      final user = User.fromJson({
        'id': 3,
        'name': null,
        'email': 123,
        'company': 'no es un objeto',
      });

      expect(user.name, '');
      expect(user.email, '');
      expect(user.companyName, '');
    });

    test('lanza FormatException si no hay id', () {
      expect(
        () => User.fromJson({'name': 'Sin id'}),
        throwsA(isA<FormatException>()),
      );
    });
  });

  test('sortName ignora títulos al inicio', () {
    User u(String name) =>
        User(id: 1, name: name, email: '', phone: '', companyName: '');

    expect(u('Mrs. Dennis Schulist').sortName, 'Dennis Schulist');
    expect(u('Leanne Graham').sortName, 'Leanne Graham');
    expect(u('Dr.').sortName, 'Dr.');
  });
}
