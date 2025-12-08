import 'package:flutter/material.dart';
import '../models/word_form_data.dart';
import 'media_chip.dart';

class SentenceCard extends StatelessWidget {
  final int index;
  final SentenceFormData data;
  final VoidCallback onDelete;
  final VoidCallback onAttachMedia;
  final void Function(int) onRemoveMedia;

  const SentenceCard({
    super.key,
    required this.index,
    required this.data,
    required this.onDelete,
    required this.onAttachMedia,
    required this.onRemoveMedia,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.blue.shade100,
                  child: Text(
                    '$index',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Sentence',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remove sentence',
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: data.textController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Sentence text',
                border: OutlineInputBorder(),
              ),
            ),
            if (data.resources.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < data.resources.length; i++)
                    MediaChip(
                      resource: data.resources[i],
                      onDelete: () => onRemoveMedia(i),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onAttachMedia,
                icon: const Icon(Icons.attach_file),
                label: const Text('Attach media'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
