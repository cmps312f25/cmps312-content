import 'package:flutter/material.dart';
import 'chip_constants.dart';

double measureChipWidth(BuildContext context, String word) {
  final tp = TextPainter(
    text: TextSpan(text: word, style: kChipLabelStyle),
    textDirection: TextDirection.ltr,
  )..layout();
  return tp.width + (kChipHorizontalPadding * 2) + 2;
}

