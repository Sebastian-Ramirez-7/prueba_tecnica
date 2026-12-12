import 'package:material_ui/material_ui.dart';

import '../../models/user.dart';

/// Tonos tipo tinta: cada usuario tiene siempre el mismo (por id).
const _lightTones = [
  (Color(0xFFF3DED3), Color(0xFF8A3B1E)), // terracota
  (Color(0xFFF1E6C8), Color(0xFF7A5A0E)), // ocre
  (Color(0xFFDDE8D5), Color(0xFF3D5E2A)), // salvia
  (Color(0xFFD8E2EE), Color(0xFF2B4A72)), // pizarra
  (Color(0xFFEADBE6), Color(0xFF6B2E5C)), // ciruela
  (Color(0xFFD6EAE5), Color(0xFF0F5E57)), // verde
];

const _darkTones = [
  (Color(0xFF3A2219), Color(0xFFF0B79F)),
  (Color(0xFF372D14), Color(0xFFE8CB7E)),
  (Color(0xFF25321F), Color(0xFFB4D29E)),
  (Color(0xFF1F2A39), Color(0xFFA9C3E6)),
  (Color(0xFF33202F), Color(0xFFDDAFD2)),
  (Color(0xFF1A322E), Color(0xFF8FD3C5)),
];

/// (fondo, texto) del avatar para [user] según el tema actual.
(Color, Color) avatarTone(BuildContext context, User user) {
  final tones = Theme.of(context).brightness == Brightness.light
      ? _lightTones
      : _darkTones;
  return tones[user.id.abs() % tones.length];
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.radius = 22});

  final User user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = avatarTone(context, user);

    return Hero(
      tag: 'avatar-${user.id}',
      child: ExcludeSemantics(
        child: CircleAvatar(
          radius: radius,
          backgroundColor: background,
          foregroundColor: foreground,
          child: Text(
            initialsOf(user.sortName),
            style: TextStyle(
              fontFamily: 'Fraunces',
              fontSize: radius * 0.72,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}

/// "Leanne Graham" -> "LG". Ignora títulos como "Mrs." para que
/// "Mrs. Dennis Schulist" quede "DS".
String initialsOf(String name) {
  final words = name
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty && !w.endsWith('.'))
      .toList();

  if (words.isEmpty) return '?';
  if (words.length == 1) return words.first[0].toUpperCase();
  return (words.first[0] + words.last[0]).toUpperCase();
}
