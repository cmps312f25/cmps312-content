import 'package:flutter/material.dart';
import 'chip_constants.dart';

class AnswerWordChip extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onRemove;
  
  const AnswerWordChip({
    super.key,
    required this.label,
    required this.color,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(kChipCornerRadius + 4),
      child: InkWell(
        onTap: onRemove,
        borderRadius: BorderRadius.circular(kChipCornerRadius + 4),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: kChipHorizontalPadding,
            vertical: kChipVerticalPadding,
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

