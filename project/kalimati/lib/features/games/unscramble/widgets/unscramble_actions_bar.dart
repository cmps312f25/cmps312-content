import 'package:flutter/material.dart';
import 'mini_action.dart';

class UnscrambleActionsBar extends StatelessWidget {
  final String wordsRemainingLabel;
  final VoidCallback onRestart;
  final VoidCallback onHint;
  final VoidCallback onShuffle;
  final String hintCaption;
  final bool hintDisabled;

  const UnscrambleActionsBar({
    super.key,
    required this.wordsRemainingLabel,
    required this.onRestart,
    required this.onHint,
    required this.onShuffle,
    required this.hintCaption,
    required this.hintDisabled,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      color: Colors.grey.shade700,
      fontWeight: FontWeight.w600,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 360;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                wordsRemainingLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle,
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.start,
                spacing: 10,
                runSpacing: 8,
                children: [
                  MiniAction(
                    icon: Icons.restart_alt,
                    label: 'Restart',
                    onTap: onRestart,
                  ),
                  MiniAction(
                    icon: Icons.lightbulb_outline,
                    label: 'Hint',
                    caption: hintCaption,
                    disabled: hintDisabled,
                    onTap: hintDisabled ? null : onHint,
                  ),
                  MiniAction(
                    icon: Icons.shuffle,
                    label: 'Shuffle',
                    onTap: onShuffle,
                  ),
                ],
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: Text(
                wordsRemainingLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 8,
                children: [
                  MiniAction(
                    icon: Icons.restart_alt,
                    label: 'Restart',
                    onTap: onRestart,
                  ),
                  MiniAction(
                    icon: Icons.lightbulb_outline,
                    label: 'Hint',
                    caption: hintCaption,
                    disabled: hintDisabled,
                    onTap: hintDisabled ? null : onHint,
                  ),
                  MiniAction(
                    icon: Icons.shuffle,
                    label: 'Shuffle',
                    onTap: onShuffle,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

