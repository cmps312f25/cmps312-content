import 'package:flutter/material.dart';
import 'package:kalimati/core/entities/resource.dart';
import 'package:kalimati/core/entities/enum/resource_type.dart';

class MediaChip extends StatelessWidget {
  final Resource resource;
  final VoidCallback onDelete;

  const MediaChip({super.key, required this.resource, required this.onDelete});

  String get _label => resource.title.isNotEmpty
      ? resource.title
      : resource.type.name.toUpperCase();

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(_label),
      avatar: Icon(_iconForType(resource.type), size: 16),
      deleteIcon: const Icon(Icons.close, size: 16),
      onDeleted: onDelete,
    );
  }

  IconData _iconForType(ResourceType type) {
    switch (type) {
      case ResourceType.photo:
        return Icons.photo_outlined;
      case ResourceType.video:
        return Icons.videocam_outlined;
      case ResourceType.website:
        return Icons.language;
      default:
        return Icons.attach_file;
    }
  }
}
