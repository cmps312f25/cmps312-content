import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalimati/core/entities/word.dart';
import 'package:kalimati/core/providers/selected_package_provider.dart';

/// State for flashcard game
class FlashcardGameState {
  final List<Word> words;
  final int currentIndex;
  final bool isFlipped;
  final Set<int> completedCards;
  final bool isPlaying;

  const FlashcardGameState({
    required this.words,
    this.currentIndex = 0,
    this.isFlipped = false,
    this.completedCards = const {},
    this.isPlaying = false,
  });

  Word get currentWord => words.isNotEmpty ? words[currentIndex] : Word.empty();

  bool get hasNext => currentIndex < words.length - 1;
  bool get hasPrevious => currentIndex > 0;
  bool get isAllComplete => completedCards.length == words.length;
  int get completedCount => completedCards.length;

  FlashcardGameState copyWith({
    List<Word>? words,
    int? currentIndex,
    bool? isFlipped,
    Set<int>? completedCards,
    bool? isPlaying,
  }) {
    return FlashcardGameState(
      words: words ?? this.words,
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
      completedCards: completedCards ?? this.completedCards,
      isPlaying: isPlaying ?? this.isPlaying,
    );
  }
}

/// Provider for flashcard game logic
class FlashcardGameNotifier extends Notifier<FlashcardGameState> {
  @override
  FlashcardGameState build() {
    final selectedPackage = ref.watch(selectedPackageProvider);
    final words = selectedPackage?.words ?? [];

    return FlashcardGameState(words: words);
  }

  void nextCard() {
    if (state.hasNext) {
      state = state.copyWith(
        currentIndex: state.currentIndex + 1,
        isFlipped: false,
      );
    }
  }

  void previousCard() {
    if (state.hasPrevious) {
      state = state.copyWith(
        currentIndex: state.currentIndex - 1,
        isFlipped: false,
      );
    }
  }

  void goToCard(int index) {
    if (index >= 0 && index < state.words.length) {
      state = state.copyWith(
        currentIndex: index,
        isFlipped: false,
      );
    }
  }

  void toggleFlip() {
    state = state.copyWith(isFlipped: !state.isFlipped);
  }

  void markComplete() {
    final updated = Set<int>.from(state.completedCards)..add(state.currentIndex);
    state = state.copyWith(completedCards: updated);

    // Auto-advance to next card if not last
    if (state.hasNext) {
      nextCard();
    }
  }

  void startPlaying() {
    state = state.copyWith(isPlaying: true);
  }

  void stopPlaying() {
    state = state.copyWith(isPlaying: false);
  }

  void restartGame() {
    state = FlashcardGameState(
      words: state.words,
      currentIndex: 0,
      isFlipped: false,
      completedCards: {},
      isPlaying: false,
    );
  }
}

final flashcardGameProvider =
    NotifierProvider<FlashcardGameNotifier, FlashcardGameState>(
  () => FlashcardGameNotifier(),
);

