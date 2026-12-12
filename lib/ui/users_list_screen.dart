import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/user_repository.dart';
import '../models/user.dart';
import '../state/users_providers.dart';
import 'user_detail_screen.dart';
import 'widgets/highlighted_text.dart';
import 'widgets/message_view.dart';
import 'widgets/skeleton_list.dart';
import 'widgets/user_avatar.dart';

class UsersListScreen extends ConsumerStatefulWidget {
  const UsersListScreen({super.key});

  @override
  ConsumerState<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends ConsumerState<UsersListScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();

  // Entrada escalonada de la lista la primera vez que llegan los datos.
  late final _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    if (ref.read(usersProvider).hasValue) _entrance.value = 1;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _entrance.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    try {
      await ref.read(usersProvider.notifier).refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(_errorMessage(error)),
            action: SnackBarAction(label: 'Reintentar', onPressed: _onRefresh),
          ),
        );
    }
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).setQuery('');
  }

  void _openDetail(User user) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => UserDetailScreen(user: user)),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(usersProvider, (previous, next) {
      final arrived = next.hasValue && !(previous?.hasValue ?? false);
      if (arrived) _entrance.forward(from: 0);
    });

    final users = ref.watch(filteredUsersProvider);
    final total = ref.watch(usersProvider).value?.length;
    final query = ref.watch(searchQueryProvider).trim();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              total: total,
              shown: users.value?.length,
              searching: query.isNotEmpty,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: _SearchField(
                controller: _searchController,
                showClear: query.isNotEmpty,
                onChanged: ref.read(searchQueryProvider.notifier).setQuery,
                onClear: _clearSearch,
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: users.when(
                  loading: () => const SkeletonList(key: ValueKey('loading')),
                  error: (error, _) => RefreshIndicator(
                    key: const ValueKey('error'),
                    onRefresh: _onRefresh,
                    child: MessageView(
                      icon: Icons.wifi_off_rounded,
                      title: 'No pudimos cargar el directorio',
                      message: _errorMessage(error),
                      action: FilledButton.icon(
                        onPressed: () => ref.read(usersProvider.notifier).retry(),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reintentar'),
                      ),
                    ),
                  ),
                  data: (list) => RefreshIndicator(
                    key: const ValueKey('data'),
                    onRefresh: _onRefresh,
                    child: list.isEmpty
                        ? _EmptyView(query: query, onClear: _clearSearch)
                        : _UserList(
                            users: list,
                            query: query,
                            entrance: _entrance,
                            onTap: _openDetail,
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.total, required this.shown, required this.searching});

  final int? total;
  final int? shown;
  final bool searching;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final subtitle = switch ((total, shown)) {
      (null, _) => ' ',
      (final t, final s?) when searching => '$s de $t',
      (1, _) => '1 persona',
      (final t, _) => '$t personas',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Directorio', style: theme.textTheme.displaySmall),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              subtitle,
              key: ValueKey(subtitle),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.showClear,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool showClear;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => FocusScope.of(context).unfocus(),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        hintText: 'Buscar por nombre',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          child: showClear
              ? IconButton(
                  key: const ValueKey('clear'),
                  tooltip: 'Limpiar búsqueda',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: onClear,
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Elemento de la lista: encabezado de letra o usuario.
sealed class _Entry {}

class _LetterEntry extends _Entry {
  _LetterEntry(this.letter);
  final String letter;
}

class _UserEntry extends _Entry {
  _UserEntry(this.user);
  final User user;
}

List<_Entry> _withLetters(List<User> users) {
  final entries = <_Entry>[];
  String? current;
  for (final user in users) {
    final name = user.sortName;
    final letter = name.isEmpty ? '#' : name[0].toUpperCase();
    if (letter != current) {
      entries.add(_LetterEntry(letter));
      current = letter;
    }
    entries.add(_UserEntry(user));
  }
  return entries;
}

class _UserList extends StatelessWidget {
  const _UserList({
    required this.users,
    required this.query,
    required this.entrance,
    required this.onTap,
  });

  final List<User> users;
  final String query;
  final Animation<double> entrance;
  final ValueChanged<User> onTap;

  @override
  Widget build(BuildContext context) {
    final entries = _withLetters(users);

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final child = switch (entries[index]) {
          _LetterEntry(:final letter) => _LetterHeader(letter),
          _UserEntry(:final user) => _UserTile(
              user: user,
              query: query,
              onTap: () => onTap(user),
            ),
        };
        return _StaggeredIn(animation: entrance, index: index, child: child);
      },
    );
  }
}

class _StaggeredIn extends StatelessWidget {
  const _StaggeredIn({required this.animation, required this.index, required this.child});

  final Animation<double> animation;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = (index * 0.05).clamp(0.0, 0.6);
    final curved = CurvedAnimation(
      parent: animation,
      curve: Interval(start, start + 0.4, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}

class _LetterHeader extends StatelessWidget {
  const _LetterHeader(this.letter);

  final String letter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: Row(
          children: [
            Text(
              letter,
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Divider()),
          ],
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({required this.user, required this.query, required this.onTap});

  final User user;
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            UserAvatar(user: user),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HighlightedText(
                    user.name,
                    query: query,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.outlineVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return const MessageView(
        icon: Icons.people_outline_rounded,
        title: 'El directorio está vacío',
        message: 'Desliza hacia abajo para volver a cargar.',
      );
    }

    return MessageView(
      icon: Icons.person_search_rounded,
      title: 'Sin resultados',
      message: 'Nadie en el directorio coincide con "$query".',
      action: OutlinedButton(
        onPressed: onClear,
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
        child: const Text('Limpiar búsqueda'),
      ),
    );
  }
}

String _errorMessage(Object error) => error is UserRepositoryException
    ? error.message
    : 'Ocurrió un error inesperado. Intenta de nuevo.';
