import 'package:flutter/material.dart';
import '../constants/package_words_theme.dart';

class DeleteWordDialog extends StatelessWidget {
  final String wordText;

  const DeleteWordDialog({
    super.key,
    required this.wordText,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: PackageWordsTheme.dialogBg,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PackageWordsTheme.borderRadius),
      ),
      title: const Text(
        'Delete Word',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: PackageWordsTheme.brandGreen,
        ),
      ),
      content: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 16),
          children: [
            const TextSpan(text: 'Remove the word '),
            TextSpan(
              text: '"$wordText"',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const TextSpan(
              text: ' from this package? This action cannot be undone.',
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.symmetric(
        horizontal: PackageWordsTheme.standardSpacing,
        vertical: 8,
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: PackageWordsTheme.brandGreen,
          ),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(
            'Cancel',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    );
  }

  /// Show the delete confirmation dialog
  static Future<bool?> show(BuildContext context, String wordText) {
    return showDialog<bool>(
      context: context,
      builder: (context) => DeleteWordDialog(wordText: wordText),
    );
  }
}

