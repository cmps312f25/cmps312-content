import 'package:flutter/material.dart';
import '../constants/package_words_theme.dart';

class PackageSummaryCard extends StatelessWidget {
  final String title;
  final int wordsCount;
  final String level;
  final String language;
  final DateTime lastUpdated;
  final int version;

  const PackageSummaryCard({
    super.key,
    required this.title,
    required this.wordsCount,
    required this.level,
    required this.language,
    required this.lastUpdated,
    required this.version,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Colors.black.withValues(alpha: 0.6);

    return Container(
      padding: const EdgeInsets.all(PackageWordsTheme.cardPadding),
      decoration: BoxDecoration(
        color: PackageWordsTheme.brandGreen,
        borderRadius: BorderRadius.circular(PackageWordsTheme.borderRadius),
        boxShadow: [
          BoxShadow(
            color: PackageWordsTheme.brandGreen.withValues(alpha: .2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _SummaryChip(
                label: 'Words',
                value: '$wordsCount',
                icon: Icons.menu_book_outlined,
              ),
              _SummaryChip(
                label: 'Level',
                value: level.isEmpty ? '—' : level,
                icon: Icons.school_outlined,
              ),
              _SummaryChip(
                label: 'Language',
                value: language.isEmpty ? '—' : language,
                icon: Icons.translate_outlined,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Last updated: ${_formatDate(lastUpdated)} [ver. $version]',
            style: TextStyle(color: muted, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(PackageWordsTheme.borderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: .4,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

