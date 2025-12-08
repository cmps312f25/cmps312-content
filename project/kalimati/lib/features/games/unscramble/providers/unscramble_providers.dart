import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalimati/core/providers/selected_package_provider.dart';
import 'unscramble_controller.dart';
import 'unscramble_state.dart';

final selectedSentencesProvider = Provider<List<String>>((ref) {
  final selectedPackage = ref.watch(selectedPackageProvider);

  final sentences = <String>[];
  if (selectedPackage != null) {
    for (final w in selectedPackage.words) {
      for (final s in w.sentences) {
        final t = s.text.trim();
        if (t.isNotEmpty) sentences.add(t);
      }
    }
  }
  return sentences;
});

final unscrambleGameProvider =
    NotifierProvider<UnscrambleGameController, UnscrambleGameState>(() {
      return UnscrambleGameController();
    });
