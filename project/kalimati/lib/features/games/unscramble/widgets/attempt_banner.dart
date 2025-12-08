import 'package:flutter/material.dart';

class AttemptBanner extends StatelessWidget {
  final bool success;
  final Color primary;
  
  const AttemptBanner({
    super.key,
    required this.success,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final color = success ? primary : Colors.redAccent;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(
            success ? Icons.check_circle : Icons.error_outline,
            color: color,
          ),
          const SizedBox(width: 8),
          Text(
            success ? "Great! That's correct." : 'Not quite. Try again.',
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

