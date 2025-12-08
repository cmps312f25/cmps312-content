import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalimati/core/entities/word.dart';
import 'package:kalimati/core/entities/resource.dart';
import 'package:kalimati/core/providers/selected_package_provider.dart';
import '../models/word_form_data.dart';

/// State for the word editor
class WordEditorState {
  final String? wordText;
  final bool isEditing;
  final List<DefinitionFormData> definitions;
  final List<SentenceFormData> sentences;
  final bool isSaving;
  final String? errorMessage;

  const WordEditorState({
    this.wordText,
    required this.isEditing,
    required this.definitions,
    required this.sentences,
    this.isSaving = false,
    this.errorMessage,
  });

  WordEditorState copyWith({
    String? wordText,
    bool? isEditing,
    List<DefinitionFormData>? definitions,
    List<SentenceFormData>? sentences,
    bool? isSaving,
    String? errorMessage,
  }) {
    return WordEditorState(
      wordText: wordText ?? this.wordText,
      isEditing: isEditing ?? this.isEditing,
      definitions: definitions ?? this.definitions,
      sentences: sentences ?? this.sentences,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
    );
  }
}

/// ViewModel for word editor
class WordEditorNotifier extends Notifier<WordEditorState> {
  Word? _originalWord;
  TextEditingController? _wordController;

  @override
  WordEditorState build() {
    return const WordEditorState(
      isEditing: false,
      definitions: [],
      sentences: [],
    );
  }

  /// Initialize with existing word for editing or empty for new word
  void initialize(Word? word) {
    _originalWord = word;
    final isEditing = word != null;

    final definitions = <DefinitionFormData>[];
    if (word?.definitions.isEmpty ?? true) {
      definitions.add(DefinitionFormData());
    } else {
      for (final def in word!.definitions) {
        definitions.add(
          DefinitionFormData(definitionText: def.text, sourceText: def.source),
        );
      }
    }

    final sentences = <SentenceFormData>[];
    if (word?.sentences.isEmpty ?? true) {
      sentences.add(SentenceFormData());
    } else {
      for (final sent in word!.sentences) {
        sentences.add(
          SentenceFormData(
            text: sent.text,
            resources: List<Resource>.from(sent.resources),
          ),
        );
      }
    }

    state = WordEditorState(
      wordText: word?.text,
      isEditing: isEditing,
      definitions: definitions,
      sentences: sentences,
    );
  }

  void setWordController(TextEditingController controller) {
    _wordController = controller;
  }

  void addDefinition() {
    final updated = List<DefinitionFormData>.from(state.definitions)
      ..add(DefinitionFormData());
    state = state.copyWith(definitions: updated);
  }

  void removeDefinition(int index) {
    if (state.definitions.length == 1) return;

    final updated = List<DefinitionFormData>.from(state.definitions);
    final removed = updated.removeAt(index);
    removed.dispose();
    state = state.copyWith(definitions: updated);
  }

  void addSentence() {
    final updated = List<SentenceFormData>.from(state.sentences)
      ..add(SentenceFormData());
    state = state.copyWith(sentences: updated);
  }

  void removeSentence(int index) {
    if (state.sentences.length == 1) return;

    final updated = List<SentenceFormData>.from(state.sentences);
    final removed = updated.removeAt(index);
    removed.dispose();
    state = state.copyWith(sentences: updated);
  }

  void updateSentenceResources(int index, List<Resource> resources) {
    final updated = List<SentenceFormData>.from(state.sentences);
    updated[index].resources = resources;
    state = state.copyWith(sentences: updated);
  }

  void removeSentenceResource(int sentenceIndex, int resourceIndex) {
    final updated = List<SentenceFormData>.from(state.sentences);
    updated[sentenceIndex].resources.removeAt(resourceIndex);
    state = state.copyWith(sentences: updated);
  }

  /// Validate and save the word
  Future<Word?> saveWord() async {
    final wordText = _wordController?.text.trim() ?? state.wordText;

    if (wordText == null || wordText.isEmpty) {
      state = state.copyWith(errorMessage: 'Word text is required');
      return null;
    }

    final sanitizedDefinitions = state.definitions
        .map((d) => d.toDefinition())
        .where((d) => d.text.isNotEmpty)
        .toList();

    final sanitizedSentences = state.sentences
        .map((s) => s.toSentence())
        .where((s) => s.text.isNotEmpty)
        .toList();

    if (sanitizedDefinitions.isEmpty || sanitizedSentences.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Add at least one definition and one sentence',
      );
      return null;
    }

    final word = Word(
      text: wordText,
      definitions: sanitizedDefinitions,
      sentences: sanitizedSentences,
      resources: _originalWord?.resources ?? [],
    );

    try {
      state = state.copyWith(isSaving: true, errorMessage: null);
      await ref
          .read(selectedPackageProvider.notifier)
          .saveWord(word, originalWord: _originalWord);
      state = state.copyWith(isSaving: false);
      return word;
    } catch (error) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to save word: $error',
      );
      return null;
    }
  }

  void dispose() {
    for (final def in state.definitions) {
      def.dispose();
    }
    for (final sent in state.sentences) {
      sent.dispose();
    }
  }
}

final wordEditorProvider =
    NotifierProvider<WordEditorNotifier, WordEditorState>(
      () => WordEditorNotifier(),
    );
