import 'package:flutter/material.dart';

class MiniAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool disabled;
  final String? caption;

  static const double _minActionWidth = 90.0;

  const MiniAction({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.disabled = false,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final color = disabled ? Colors.black26 : Colors.black54;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: _minActionWidth),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: disabled ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                    if (caption != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        caption!,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: color),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

