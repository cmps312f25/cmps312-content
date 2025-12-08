import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:kalimati/core/providers/selected_package_provider.dart';
import 'package:kalimati/features/games/matching/entities/match_pair.dart';
import 'package:kalimati/features/games/matching/entities/matching_state.dart';
import 'package:kalimati/features/games/matching/providers/matching_controller.dart';

final ttsProvider = Provider<FlutterTts>((ref) => FlutterTts());

final pairsProvider = Provider<List<MatchPair>>((ref) {
  final pkg = ref.watch(selectedPackageProvider);
  if (pkg == null) return const <MatchPair>[];
  return pkg.words
      .where((w) => w.text.trim().isNotEmpty && w.definitions.isNotEmpty)
      .map((w) => MatchPair(word: w, definition: w.definitions.first))
      .take(8)
      .toList();
});

final gameProvider = NotifierProvider<GameController, GameState>(() {
  return GameController();
});
