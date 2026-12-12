import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:user_directory/data/user_repository.dart';
import 'package:user_directory/models/user.dart';

const sampleUsers = [
  User(
    id: 1,
    name: 'Leanne Graham',
    email: 'Sincere@april.biz',
    phone: '1-770-736-8031',
    companyName: 'Romaguera-Crona',
  ),
  User(
    id: 2,
    name: 'Ervin Howell',
    email: 'Shanna@melissa.tv',
    phone: '010-692-6593',
    companyName: 'Deckow-Crist',
  ),
  User(
    id: 3,
    name: 'Clementine Bauch',
    email: 'Nathan@yesenia.net',
    phone: '1-463-123-4447',
    companyName: 'Romaguera-Jacobson',
  ),
];

/// Repositorio falso: cada llamada a [fetchUsers] ejecuta [onFetch].
class FakeUserRepository extends UserRepository {
  FakeUserRepository(this.onFetch)
      : super(MockClient((_) async => http.Response('[]', 200)));

  FakeUserRepository.withUsers(List<User> users) : this(() async => users);

  Future<List<User>> Function() onFetch;

  @override
  Future<List<User>> fetchUsers() => onFetch();
}
