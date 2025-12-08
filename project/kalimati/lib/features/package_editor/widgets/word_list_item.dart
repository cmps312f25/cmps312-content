import 'package:flutter/material.dart';
import 'package:kalimati/core/entities/word.dart';
import '../constants/package_words_theme.dart';

class WordListItem extends StatelessWidget {
  final int index;
  final Word word;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const WordListItem({
    super.key,
    required this.index,
    required this.word,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(PackageWordsTheme.borderRadius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _IndexBadge(index: index),
            const SizedBox(width: 12),
            Expanded(
              child: _WordContent(word: word),
            ),
            const SizedBox(width: 12),
            _ActionButtons(
              onEdit: onEdit,
              onDelete: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _IndexBadge extends StatelessWidget {
  final int index;

  const _IndexBadge({required this.index});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 20,
      backgroundColor: PackageWordsTheme.accentYellow,
      child: Text(
        index.toString(),
        style: const TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _WordContent extends StatelessWidget {
  final Word word;

  const _WordContent({required this.word});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          word.text,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 6,
          children: [
            _InfoPill(
              icon: Icons.description_outlined,
              count: word.definitions.length,
              label: 'definition',
            ),
            _InfoPill(
              icon: Icons.chat_outlined,
              count: word.sentences.length,
              label: 'sentence',
            ),
            if (word.resources.isNotEmpty)
              _InfoPill(
                icon: Icons.link_outlined,
                count: word.resources.length,
                label: 'resource',
              ),
          ],
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;

  const _InfoPill({
    required this.icon,
    required this.count,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final pluralLabel = count == 1 ? label : '${label}s';
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.black54),
          const SizedBox(width: 6),
          Text(
            '$count $pluralLabel',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ActionButtons({
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CircleActionButton(
          icon: Icons.edit_outlined,
          color: Colors.blue[700]!,
          onTap: onEdit,
          tooltip: 'Edit word',
        ),
        const SizedBox(height: 10),
        _CircleActionButton(
          icon: Icons.delete_outline,
          color: Colors.red[600]!,
          onTap: onDelete,
          tooltip: 'Delete word',
        ),
      ],
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String tooltip;

  const _CircleActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.1),
          ),
          child: Icon(icon, color: color),
        ),
      ),
    );
  }
}

