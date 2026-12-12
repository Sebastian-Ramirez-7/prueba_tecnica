import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:user_directory/data/user_repository.dart';
import 'package:user_directory/models/user.dart';
import 'package:user_directory/state/users_providers.dart';
import 'package:user_directory/ui/users_list_screen.dart';
import 'package:user_directory/ui/widgets/skeleton_list.dart';

import '../fakes.dart';

Widget _app(FakeUserRepository repo) => ProviderScope(
      overrides: [userRepositoryProvider.overrideWithValue(repo)],
      retry: (_, _) => null,
      child: const MaterialApp(home: UsersListScreen()),
    );

void main() {
  testWidgets('muestra loader y luego nombre y email', (tester) async {
    final response = Completer<List<User>>();
    await tester.pumpWidget(_app(FakeUserRepository(() => response.future)));

    expect(find.byType(SkeletonList), findsOneWidget);

    response.complete(sampleUsers);
    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Sincere@april.biz'), findsOneWidget);
  });

  testWidgets('error -> Reintentar -> loader -> lista', (tester) async {
    final repo = FakeUserRepository(
      () async => throw const UserRepositoryException('Sin conexión a internet.'),
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.text('Sin conexión a internet.'), findsOneWidget);

    final response = Completer<List<User>>();
    repo.onFetch = () => response.future;
    await tester.tap(find.text('Reintentar'));
    await tester.pump();

    expect(find.byType(SkeletonList), findsOneWidget);

    response.complete(sampleUsers);
    await tester.pumpAndSettle();

    expect(find.text('Ervin Howell'), findsOneWidget);
  });

  testWidgets('buscador filtra y muestra estado vacío', (tester) async {
    await tester.pumpWidget(_app(FakeUserRepository.withUsers(sampleUsers)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ervin');
    await tester.pump();
    expect(find.text('Leanne Graham'), findsNothing);
    expect(find.text('1 de 3'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('Sin resultados'), findsOneWidget);

    await tester.tap(find.text('Limpiar búsqueda'));
    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('3 personas'), findsOneWidget);
  });

  testWidgets('al tocar un usuario abre su detalle', (tester) async {
    await tester.pumpWidget(_app(FakeUserRepository.withUsers(sampleUsers)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clementine Bauch'));
    await tester.pumpAndSettle();

    expect(find.text('Romaguera-Jacobson'), findsWidgets);
    expect(find.text('1-463-123-4447'), findsOneWidget);
  });
}
