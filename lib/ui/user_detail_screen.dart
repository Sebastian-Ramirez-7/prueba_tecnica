import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/user.dart';
import 'widgets/user_avatar.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (toneBackground, _) = avatarTone(context, user);

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      extendBodyBehindAppBar: true,
      body: ListView(
        padding: EdgeInsets.only(bottom: 32 + MediaQuery.paddingOf(context).bottom),
        children: [
          // Encabezado tipo tarjeta de contacto, con el tono del avatar.
          Container(
            padding: EdgeInsets.fromLTRB(
              24,
              MediaQuery.paddingOf(context).top + kToolbarHeight,
              24,
              28,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [toneBackground, colors.surface],
              ),
            ),
            child: Column(
              children: [
                UserAvatar(user: user, radius: 48),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                if (user.username.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '@${user.username}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (user.companyName.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _CompanyChip(user.companyName),
                ],
              ],
            ),
          ),
          _Section(
            title: 'Contacto',
            rows: [
              _InfoRow(Icons.mail_outline_rounded, 'Email', user.email),
              _InfoRow(Icons.call_outlined, 'Teléfono', user.phone),
              _InfoRow(Icons.language_rounded, 'Sitio web', user.website),
            ],
          ),
          _Section(
            title: 'Trabajo',
            rows: [
              _InfoRow(Icons.business_outlined, 'Empresa', user.companyName),
            ],
          ),
          _Section(
            title: 'Dirección',
            rows: [
              _InfoRow(
                Icons.place_outlined,
                'Domicilio',
                user.address?.formatted ?? '',
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Toca un dato para copiarlo',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompanyChip extends StatelessWidget {
  const _CompanyChip(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.business_rounded, size: 16, color: colors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w500, color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});

  final String title;
  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Semantics(
              header: true,
              child: Text(title.toUpperCase(), style: theme.textTheme.labelSmall),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(
                children: [
                  for (final (i, row) in rows.indexed) ...[
                    if (i > 0) const Divider(indent: 56),
                    _InfoTile(row),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(this.row);

  final _InfoRow row;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: row.value));
    await HapticFeedback.selectionClick();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${row.label} copiado'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final available = row.value.isNotEmpty;

    return InkWell(
      onTap: available ? () => _copy(context) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Icon(row.icon, color: colors.onSurfaceVariant),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    available ? row.value : 'No disponible',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: available ? colors.onSurface : colors.onSurfaceVariant,
                      fontStyle: available ? null : FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            if (available)
              IconButton(
                tooltip: 'Copiar ${row.label.toLowerCase()}',
                icon: const Icon(Icons.copy_rounded, size: 20),
                color: colors.onSurfaceVariant,
                onPressed: () => _copy(context),
              ),
          ],
        ),
      ),
    );
  }
}
