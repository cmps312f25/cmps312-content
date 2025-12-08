import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalimati/core/entities/learning_package.dart';
import 'package:kalimati/core/entities/word.dart';
import 'package:kalimati/core/providers/selected_package_provider.dart';
import 'package:kalimati/features/package_editor/screens/word_editor.dart';
import 'package:kalimati/features/package_editor/constants/package_words_theme.dart';
import 'package:kalimati/features/package_editor/widgets/empty_words_state.dart';
import 'package:kalimati/features/package_editor/widgets/delete_word_dialog.dart';
import 'package:kalimati/features/package_editor/widgets/package_summary_card.dart';
import 'package:kalimati/features/package_editor/widgets/word_list_item.dart';
import 'package:kalimati/features/package_editor/widgets/package_words_bottom_actions.dart';

/// Screen for managing words in a learning package
class PackageWordsScreen extends ConsumerWidget {
  const PackageWordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPackage = ref.watch(selectedPackageProvider);

    if (selectedPackage == null) {
      return _buildNoPackageSelected(context);
    }

    final title = selectedPackage.title.isEmpty
        ? 'Untitled Package'
        : selectedPackage.title;

    return Scaffold(
      backgroundColor: PackageWordsTheme.pageBg,
      appBar: _buildAppBar(title),
      body: _PackageWordsContent(package: selectedPackage),
    );
  }

  PreferredSizeWidget _buildAppBar(String title) {
    return AppBar(
      backgroundColor: PackageWordsTheme.headerTint,
      title: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildNoPackageSelected(BuildContext context) {
    return Scaffold(
      backgroundColor: PackageWordsTheme.pageBg,
      appBar: _buildAppBar('Select a Package'),
      body: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_stories_outlined, size: 52, color: Colors.black54),
            SizedBox(height: 20),
            Text(
              'No package selected',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 8),
            Text(
              'Choose a learning package from the dashboard to manage its words.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _PackageWordsContent extends ConsumerWidget {
  final LearningPackage package;

  const _PackageWordsContent({required this.package});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = package.words;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: PackageSummaryCard(
            title: package.title.isEmpty ? 'Untitled Package' : package.title,
            wordsCount: words.length,
            level: package.level,
            language: package.language,
            lastUpdated: package.lastUpdateDate,
            version: package.version,
          ),
        ),
        Expanded(
          child: words.isEmpty
              ? const EmptyWordsState()
              : _WordsList(words: words),
        ),
        PackageWordsBottomActions(
          onAddWord: () => _openWordEditor(context, ref),
        ),
      ],
    );
  }

  Future<void> _openWordEditor(BuildContext context, WidgetRef ref, {Word? word}) async {
    await Navigator.of(context).push<Word>(
      MaterialPageRoute(
        builder: (_) => WordEditor(args: WordEditorArgs(word: word)),
      ),
    );
  }
}

class _WordsList extends ConsumerWidget {
  final List<Word> words;

  const _WordsList({required this.words});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      itemCount: words.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final word = words[index];
        return WordListItem(
          index: index + 1,
          word: word,
          onEdit: () => _handleEditWord(context, ref, word),
          onDelete: () => _handleDeleteWord(context, ref, word),
        );
      },
    );
  }

  void _handleEditWord(BuildContext context, WidgetRef ref, Word word) {
    _openWordEditor(context, ref, word: word);
  }

  Future<void> _handleDeleteWord(
    BuildContext context,
    WidgetRef ref,
    Word word,
  ) async {
    final confirmed = await DeleteWordDialog.show(context, word.text);
    
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    
    try {
      await ref.read(selectedPackageProvider.notifier).removeWord(word);
      messenger.showSnackBar(
        SnackBar(content: Text('"${word.text}" removed successfully.')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Error removing word: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _openWordEditor(BuildContext context, WidgetRef ref, {Word? word}) async {
    await Navigator.of(context).push<Word>(
      MaterialPageRoute(
        builder: (_) => WordEditor(args: WordEditorArgs(word: word)),
      ),
    );
  }
}

