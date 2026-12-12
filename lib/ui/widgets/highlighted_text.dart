import 'package:material_ui/material_ui.dart';

/// Texto que resalta la primera coincidencia de [query] (sin distinguir
/// mayúsculas). Sirve para que se vea por qué un resultado aparece.
class HighlightedText extends StatelessWidget {
  const HighlightedText(this.text, {super.key, required this.query, this.style});

  final String text;
  final String query;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final start = q.isEmpty ? -1 : text.toLowerCase().indexOf(q);

    if (start < 0) {
      return Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
    }

    final colors = Theme.of(context).colorScheme;
    final end = start + q.length;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: text.substring(start, end),
            style: TextStyle(
              backgroundColor: colors.primaryContainer,
              color: colors.primary,
            ),
          ),
          TextSpan(text: text.substring(end)),
        ],
      ),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
