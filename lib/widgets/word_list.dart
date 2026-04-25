import 'package:flutter/material.dart';

import '../ds/app_colors.dart';

/// Horizontal scrollable list of target words. Each entry is a pill that
/// turns dim and gets a strike-through once the word has been found.
class WordList extends StatelessWidget {
  const WordList({
    required this.words,
    required this.foundFlags,
    super.key,
  });

  final List<String> words;
  final List<bool> foundFlags;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        separatorBuilder: (BuildContext _, int __) => const SizedBox(width: 8),
        itemCount: words.length,
        itemBuilder: (BuildContext _, int idx) {
          return _WordPill(label: words[idx], found: foundFlags[idx]);
        },
      ),
    );
  }
}

class _WordPill extends StatelessWidget {
  const _WordPill({required this.label, required this.found});

  final String label;
  final bool found;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: found
            ? LinearGradient(
                colors: <Color>[
                  cs.surfaceContainerHigh.withOpacity(0.7),
                  cs.surfaceContainerHighest.withOpacity(0.7),
                ],
              )
            : const LinearGradient(
                colors: <Color>[Color(0xFFFFFCE6), AppColors.secondary],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
        border: Border.all(
          color: found ? cs.outlineVariant : const Color(0xFF7A5A1E),
          width: 1.4,
        ),
        boxShadow: found
            ? const <BoxShadow>[]
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (found) ...<Widget>[
            Icon(Icons.check_circle, size: 16, color: cs.primary),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              letterSpacing: 0.6,
              color: found ? cs.onSurfaceVariant : AppColors.background,
              decoration: found
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              decorationThickness: 2,
              decorationColor: cs.primary,
            ),
          ),
        ],
      ),
    );
  }
}
