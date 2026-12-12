import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/user_repository.dart';
import '../models/user.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return UserRepository(client);
});

final usersProvider = AsyncNotifierProvider<UsersNotifier, List<User>>(
  UsersNotifier.new,
);

class UsersNotifier extends AsyncNotifier<List<User>> {
  @override
  Future<List<User>> build() => ref.watch(userRepositoryProvider).fetchUsers();

  /// Botón "Reintentar": vuelve a mostrar el loader y pide de nuevo.
  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(userRepositoryProvider).fetchUsers(),
    );
  }

  /// Pull-to-refresh: mantiene la lista actual mientras carga. Si falla,
  /// el estado no cambia y el error se propaga para que la UI lo avise.
  Future<void> refresh() async {
    final users = await ref.read(userRepositoryProvider).fetchUsers();
    state = AsyncData(users);
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

/// Lista ordenada alfabéticamente y filtrada por nombre. Siempre parte de la
/// lista original de [usersProvider], así que al refrescar se conserva la
/// búsqueda.
final filteredUsersProvider = Provider<AsyncValue<List<User>>>((ref) {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return ref.watch(usersProvider).whenData((list) {
    final result = query.isEmpty
        ? [...list]
        : list.where((u) => u.name.toLowerCase().contains(query)).toList();
    return result
      ..sort((a, b) => a.sortName.toLowerCase().compareTo(b.sortName.toLowerCase()));
  });
});
