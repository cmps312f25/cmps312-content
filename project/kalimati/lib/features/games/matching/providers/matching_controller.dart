import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalimati/core/entities/definition.dart';
import 'package:kalimati/core/entities/word.dart';
import 'package:kalimati/core/providers/selected_package_provider.dart';
import 'package:kalimati/features/games/matching/entities/match_pair.dart';
import 'package:kalimati/features/games/matching/entities/matching_state.dart';

class GameController extends Notifier<GameState> {
  @override
  GameState build() {
    // Get pairs directly from selected package
    final pkg = ref.watch(selectedPackageProvider);
    final pairs = pkg == null
        ? <MatchPair>[]
        : pkg.words
              .where(
                (w) => w.text.trim().isNotEmpty && w.definitions.isNotEmpty,
              )
              .map((w) => MatchPair(word: w, definition: w.definitions.first))
              .take(8)
              .toList();

    // Always return a fresh initial state
    return _initialState(pairs);
  }

  static GameState _initialState(List<MatchPair> pairs) {
    final left = pairs.map((p) => p.word).toList()..shuffle();
    final right = pairs.map((p) => p.definition).toList()..shuffle();
    return GameState(
      pairs: pairs,
      words: left,
      definitions: right,
      selectedWordIndex: null,
      selectedDefIndex: null,
      pendingSide: PickSide.none,
      matched: <Word, Definition>{},
      attempts: 0,
      score: 0,
      feedback: '',
    );
  }

  bool _isMatch(Word w, Definition d) =>
      state.pairs.any((p) => p.word == w && p.definition == d);

  void selectWord(int filteredIndex) {
    // Get unmatched words
    final unmatched = state.words.where((w) => !state.matched.containsKey(w)).toList();
    if (filteredIndex >= unmatched.length) return;
    
    // Find original index in full list
    final word = unmatched[filteredIndex];
    final index = state.words.indexOf(word);
    if (index == -1) return;
    
    if (state.pendingSide == PickSide.none ||
        state.pendingSide == PickSide.word) {
      state = state.copyWith(
        selectedWordIndex: index,
        pendingSide: PickSide.word,
        feedback: '',
      );
      return;
    }
    if (state.pendingSide == PickSide.definition) {
      state = state.copyWith(selectedWordIndex: index);
      _resolveAttemptAndReset();
    }
  }

  void selectDefinition(int filteredIndex) {
    // Get unmatched definitions
    final unmatched = state.definitions.where((d) => !state.matched.containsValue(d)).toList();
    if (filteredIndex >= unmatched.length) return;
    
    // Find original index in full list
    final definition = unmatched[filteredIndex];
    final index = state.definitions.indexOf(definition);
    if (index == -1) return;
    
    if (state.pendingSide == PickSide.none ||
        state.pendingSide == PickSide.definition) {
      state = state.copyWith(
        selectedDefIndex: index,
        pendingSide: PickSide.definition,
        feedback: '',
      );
      return;
    }
    if (state.pendingSide == PickSide.word) {
      state = state.copyWith(selectedDefIndex: index);
      _resolveAttemptAndReset();
    }
  }

  void _resolveAttemptAndReset() {
    final wi = state.selectedWordIndex;
    final di = state.selectedDefIndex;
    if (wi == null || di == null) return;

    final w = state.words[wi];
    final d = state.definitions[di];
    final nextAttempts = state.attempts + 1;

    if (_isMatch(w, d)) {
      final next = Map<Word, Definition>.from(state.matched)..[w] = d;
      state = state.copyWith(
        matched: next,
        score: next.length,
        feedback: '✅ Correct!',
        attempts: nextAttempts,
      );
    } else {
      state = state.copyWith(
        feedback: '❌ Not quite, try again.',
        attempts: nextAttempts,
      );
    }

    state = state.copyWith(
      selectedWordIndex: null,
      selectedDefIndex: null,
      pendingSide: PickSide.none,
    );
  }

  void restartGame() {
    // Create completely fresh lists from pairs to avoid any reference issues
    final freshWords = state.pairs.map((p) => p.word).toList()..shuffle();
    final freshDefs = state.pairs.map((p) => p.definition).toList()..shuffle();
    
    state = GameState(
      pairs: state.pairs,
      words: freshWords,
      definitions: freshDefs,
      selectedWordIndex: null,
      selectedDefIndex: null,
      pendingSide: PickSide.none,
      matched: <Word, Definition>{},
      attempts: 0,
      score: 0,
      feedback: '',
    );
  }

  bool isFinished() => state.matched.length >= state.pairs.length;
}
