import 'package:flutter/material.dart';
import 'chip_constants.dart';

class PoolWordChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  
  const PoolWordChip({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      borderRadius: BorderRadius.circular(kChipCornerRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(kChipCornerRadius),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: kChipHorizontalPadding,
            vertical: kChipVerticalPadding,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black12),
            borderRadius: BorderRadius.circular(kChipCornerRadius),
          ),
          child: Text(label, style: kChipLabelStyle),
        ),
      ),
    );
  }
}

