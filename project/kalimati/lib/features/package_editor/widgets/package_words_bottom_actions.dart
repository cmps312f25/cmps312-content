import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/package_words_theme.dart';

class PackageWordsBottomActions extends StatelessWidget {
  final VoidCallback onAddWord;

  const PackageWordsBottomActions({
    super.key,
    required this.onAddWord,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Row(
          children: [
            Expanded(
              child: _EditPackageButton(
                onPressed: () => context.push('/package-editor'),
              ),
            ),
            const SizedBox(width: PackageWordsTheme.standardSpacing),
            Flexible(
              flex: 0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 140),
                child: _AddWordButton(onPressed: onAddWord),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditPackageButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _EditPackageButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.edit_outlined),
      label: const Text(
        'Edit Package Details',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.black87,
        backgroundColor: Colors.white,
        side: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
        padding: const EdgeInsets.symmetric(
          horizontal: PackageWordsTheme.standardSpacing,
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PackageWordsTheme.standardSpacing),
        ),
      ),
    );
  }
}

class _AddWordButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _AddWordButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded),
      label: const Text(
        'Add Word',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: PackageWordsTheme.brandGreen,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: PackageWordsTheme.standardSpacing,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PackageWordsTheme.standardSpacing),
        ),
      ),
    );
  }
}

