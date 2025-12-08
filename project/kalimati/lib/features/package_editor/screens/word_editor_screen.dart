import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalimati/core/entities/word.dart';
import 'package:kalimati/core/entities/resource.dart';
import 'package:kalimati/features/package_editor/screens/resource_editor_page.dart';
import 'package:kalimati/features/package_editor/providers/word_editor_provider.dart';
import 'package:kalimati/features/package_editor/widgets/word_editor_section_header.dart';
import 'package:kalimati/features/package_editor/widgets/definition_card.dart';
import 'package:kalimati/features/package_editor/widgets/sentence_card.dart';
import 'package:kalimati/features/package_editor/constants/package_words_theme.dart';

/// Arguments for WordEditorScreen
class WordEditorArgs {
  const WordEditorArgs({this.word});
  final Word? word;
}

/// Screen for adding or editing a word in a learning package
class WordEditorScreen extends ConsumerStatefulWidget {
  final WordEditorArgs? args;

  const WordEditorScreen({super.key, this.args});

  @override
  ConsumerState<WordEditorScreen> createState() => _WordEditorScreenState();
}

class _WordEditorScreenState extends ConsumerState<WordEditorScreen> {
  late final TextEditingController _wordController;

  @override
  void initState() {
    super.initState();
    _wordController = TextEditingController(
      text: widget.args?.word?.text ?? '',
    );

    // Initialize the provider with the word data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(wordEditorProvider.notifier)
        ..initialize(widget.args?.word)
        ..setWordController(_wordController);
    });
  }

  @override
  void dispose() {
    _wordController.dispose();
    ref.read(wordEditorProvider.notifier).dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(wordEditorProvider);

    return Scaffold(
      backgroundColor: PackageWordsTheme.headerTint,
      appBar: AppBar(
        title: Text(state.isEditing ? 'Edit Word' : 'Add Word'),
        backgroundColor: PackageWordsTheme.headerTint,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              state.isEditing
                  ? _WordDisplay(wordText: state.wordText!)
                  : _WordInputField(controller: _wordController),
              const SizedBox(height: 32),
              _DefinitionsSection(),
              const SizedBox(height: 32),
              _SentencesSection(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _WordEditorBottomBar(
        isSaving: state.isSaving,
        onSave: _handleSave,
      ),
    );
  }

  Future<void> _handleSave() async {
    final word = await ref.read(wordEditorProvider.notifier).saveWord();

    if (word != null && mounted) {
      Navigator.of(context).pop(word);
    } else {
      final error = ref.read(wordEditorProvider).errorMessage;
      if (error != null && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
    }
  }
}

/// Widget for displaying word when editing
class _WordDisplay extends StatelessWidget {
  final String wordText;

  const _WordDisplay({required this.wordText});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Word',
              style: TextStyle(
                fontSize: 13,
                letterSpacing: .4,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              wordText,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget for word input field when adding new word
class _WordInputField extends StatelessWidget {
  final TextEditingController controller;

  const _WordInputField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Word',
            hintText: 'Enter a new word',
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}

/// Section for managing definitions
class _DefinitionsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wordEditorProvider);
    final notifier = ref.read(wordEditorProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WordEditorSectionHeader(
          title: 'Definitions',
          count: state.definitions.length,
          onAdd: notifier.addDefinition,
        ),
        if (state.definitions.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'No definitions yet. Add one to explain the word meaning.',
              style: TextStyle(color: Colors.black54),
            ),
          ),
        for (int i = 0; i < state.definitions.length; i++) ...[
          const SizedBox(height: 12),
          DefinitionCard(
            index: i + 1,
            data: state.definitions[i],
            onDelete: () => _handleDeleteDefinition(context, ref, i),
          ),
        ],
      ],
    );
  }

  Future<void> _handleDeleteDefinition(
    BuildContext context,
    WidgetRef ref,
    int index,
  ) async {
    final state = ref.read(wordEditorProvider);

    if (state.definitions.length == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one definition is required.')),
      );
      return;
    }

    final confirmed = await _showDeleteConfirmation(
      context,
      title: 'Delete Definition',
      message:
          'Are you sure you want to delete Definition ${index + 1}? '
          'This cannot be undone.',
    );

    if (confirmed == true) {
      ref.read(wordEditorProvider.notifier).removeDefinition(index);
    }
  }
}

/// Section for managing sentences
class _SentencesSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wordEditorProvider);
    final notifier = ref.read(wordEditorProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WordEditorSectionHeader(
          title: 'Sentences',
          count: state.sentences.length,
          onAdd: notifier.addSentence,
        ),
        if (state.sentences.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'Use example sentences to show the word in context.',
              style: TextStyle(color: Colors.black54),
            ),
          ),
        for (int i = 0; i < state.sentences.length; i++) ...[
          const SizedBox(height: 12),
          SentenceCard(
            index: i + 1,
            data: state.sentences[i],
            onDelete: () => _handleDeleteSentence(context, ref, i),
            onAttachMedia: () => _handleAttachMedia(context, ref, i),
            onRemoveMedia: (resourceIndex) =>
                _handleRemoveMedia(context, ref, i, resourceIndex),
          ),
        ],
      ],
    );
  }

  Future<void> _handleDeleteSentence(
    BuildContext context,
    WidgetRef ref,
    int index,
  ) async {
    final state = ref.read(wordEditorProvider);

    if (state.sentences.length == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one sentence is required.')),
      );
      return;
    }

    final confirmed = await _showDeleteConfirmation(
      context,
      title: 'Delete Sentence',
      message:
          'Are you sure you want to delete Sentence ${index + 1}? '
          'This cannot be undone.',
    );

    if (confirmed == true) {
      ref.read(wordEditorProvider.notifier).removeSentence(index);
    }
  }

  Future<void> _handleAttachMedia(
    BuildContext context,
    WidgetRef ref,
    int sentenceIndex,
  ) async {
    final state = ref.read(wordEditorProvider);
    final sentenceData = state.sentences[sentenceIndex];
    final sentence = sentenceData.textController.text.trim();

    if (sentence.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the sentence before attaching media.'),
        ),
      );
      return;
    }

    final updatedResources = await Navigator.of(context).push<List<Resource>>(
      MaterialPageRoute(
        builder: (_) => ResourceEditorPage(
          sentenceText: sentence,
          initialResources: List<Resource>.from(sentenceData.resources),
        ),
      ),
    );

    if (updatedResources != null) {
      ref
          .read(wordEditorProvider.notifier)
          .updateSentenceResources(sentenceIndex, updatedResources);
    }
  }

  Future<void> _handleRemoveMedia(
    BuildContext context,
    WidgetRef ref,
    int sentenceIndex,
    int resourceIndex,
  ) async {
    final confirmed = await _showDeleteConfirmation(
      context,
      title: 'Delete Media',
      message:
          'Remove this media attachment from Sentence ${sentenceIndex + 1}? '
          'This cannot be undone.',
    );

    if (confirmed == true) {
      ref
          .read(wordEditorProvider.notifier)
          .removeSentenceResource(sentenceIndex, resourceIndex);
    }
  }
}

/// Bottom bar with save/cancel buttons
class _WordEditorBottomBar extends StatelessWidget {
  final bool isSaving;
  final VoidCallback onSave;

  const _WordEditorBottomBar({required this.isSaving, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: isSaving ? null : onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: PackageWordsTheme.brandGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Show delete confirmation dialog
Future<bool?> _showDeleteConfirmation(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: PackageWordsTheme.dialogBg,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PackageWordsTheme.borderRadius),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: PackageWordsTheme.brandGreen,
        ),
      ),
      content: Text(
        message,
        style: const TextStyle(fontSize: 16, color: Colors.black87),
      ),
      actionsPadding: const EdgeInsets.symmetric(
        horizontal: PackageWordsTheme.standardSpacing,
        vertical: 8,
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: PackageWordsTheme.brandGreen,
          ),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(
            'Cancel',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}
