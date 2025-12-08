import 'package:flutter/material.dart';
import 'chip_constants.dart';

class BlankChip extends StatelessWidget {
  final double width;
  final Color borderColor;
  
  const BlankChip({
    super.key,
    required this.width,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      constraints: BoxConstraints(minHeight: kChipVerticalPadding * 2 + 16),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(kChipCornerRadius),
        border: Border.all(color: borderColor),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: kChipHorizontalPadding,
        vertical: kChipVerticalPadding - 6,
      ),
    );
  }
}

