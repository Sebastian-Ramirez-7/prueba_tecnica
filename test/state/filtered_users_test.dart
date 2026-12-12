import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_directory/state/users_providers.dart';

import '../fakes.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        userRepositoryProvider.overrideWithValue(
          FakeUserRepository.withUsers(sampleUsers),
        ),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
  });

  Future<List<String>> namesFor(String query) async {
    await container.read(usersProvider.future);
    container.read(searchQueryProvider.notifier).setQuery(query);
    final users = container.read(filteredUsersProvider).requireValue;
    return users.map((u) => u.name).toList();
  }

  test('sin búsqueda regresa todos en orden alfabético', () async {
    expect(await namesFor(''), ['Clementine Bauch', 'Ervin Howell', 'Leanne Graham']);
  });

  test('ignora mayúsculas y espacios', () async {
    expect(await namesFor('  leANNE '), ['Leanne Graham']);
  });

  test('busca solo por nombre', () async {
    // "april" aparece en el email de Leanne, no en un nombre.
    expect(await namesFor('april'), isEmpty);
  });
}
