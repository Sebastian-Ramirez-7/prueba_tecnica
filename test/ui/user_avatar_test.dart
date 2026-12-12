import 'package:flutter_test/flutter_test.dart';
import 'package:user_directory/ui/widgets/user_avatar.dart';

void main() {
  test('initialsOf', () {
    expect(initialsOf('Leanne Graham'), 'LG');
    expect(initialsOf('Mrs. Dennis Schulist'), 'DS');
    expect(initialsOf('Clementina DuBuque'), 'CD');
    expect(initialsOf('cher'), 'C');
    expect(initialsOf('   '), '?');
  });
}
