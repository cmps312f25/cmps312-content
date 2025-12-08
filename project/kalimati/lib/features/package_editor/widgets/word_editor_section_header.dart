import 'package:flutter/material.dart';

class WordEditorSectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final VoidCallback onAdd;

  const WordEditorSectionHeader({
    super.key,
    required this.title,
    required this.count,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '$title ($count)',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: const Text('Add'),
        ),
      ],
    );
  }
}
