import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalimati/core/entities/sentence.dart';
import 'package:kalimati/core/entities/word.dart';
import 'package:kalimati/core/entities/definition.dart';
import 'package:kalimati/features/games/game_providers.dart';
import 'package:kalimati/features/games/matching/providers/matching_providers.dart';
import 'package:kalimati/features/games/matching/widgets/matching_widgets.dart';
import 'package:kalimati/core/providers/selected_package_provider.dart';

class MatchingScreen extends ConsumerStatefulWidget {
  const MatchingScreen({super.key});

  @override
  ConsumerState<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends ConsumerState<MatchingScreen> {
  static const Color _green = Color(0xFF2E7D32);
  static const Color _bg = Color(0xFFF6F2F7);

  @override
  Widget build(BuildContext context) {
    final pkg = ref.watch(selectedPackageProvider);
    final myPackageKey = (pkg?.packageId.toString() ?? pkg?.title ?? 'unknown')
        .trim();

    ref.listen<Map<String, int>>(packageResetTicksProvider, (prev, next) {
      final prevTick = prev?[myPackageKey] ?? 0;
      final nextTick = next[myPackageKey] ?? 0;
      if (nextTick != prevTick) {
        // Invalidate to rebuild from scratch with fresh state
        ref.invalidate(gameProvider);
      }
    });

    final game = ref.watch(gameProvider);
    final controller = ref.read(gameProvider.notifier);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          elevation: 0,
          title: const Text('Match Words to Definitions'),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'Restart',
              icon: const Icon(Icons.refresh),
              onPressed: () async {
                await _stopSpeaking();
                controller.restartGame();
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: game.feedback.isNotEmpty
                        ? FeedbackBanner(text: game.feedback)
                        : const SizedBox.shrink(),
                  ),
                  if (game.pairs.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.purple.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.purple.shade200),
                      ),
                      child: Text(
                        '${game.matched.length}/${game.pairs.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.purple.shade900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                ],
              ),
              if (game.matched.isNotEmpty) ...[
                const SizedBox(height: 10),
                _MatchedPairsSection(
                  matched: game.matched,
                  attempts: game.attempts,
                ),
              ],
              const SizedBox(height: 10),
              Expanded(
                child: Builder(
                  builder: (context) {
                    final unmatchedWords = game.words
                        .where((w) => !game.matched.containsKey(w))
                        .toList();
                    final unmatchedDefs = game.definitions
                        .where((d) => !game.matched.containsValue(d))
                        .toList();
                    final allMatched =
                        unmatchedWords.isEmpty && unmatchedDefs.isEmpty;

                    if (allMatched) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.celebration,
                              size: 64,
                              color: Colors.green.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Perfect! All Matched! 🎉',
                              style: TextStyle(
                                fontSize: 24,
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Row(
                      children: [
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              // Only show selection if the selected word is not matched
                              int? actualSelectedIndex;
                              if (game.selectedWordIndex != null &&
                                  game.selectedWordIndex! < game.words.length) {
                                final selectedWord =
                                    game.words[game.selectedWordIndex!];
                                if (!game.matched.containsKey(selectedWord)) {
                                  final idx = unmatchedWords.indexOf(
                                    selectedWord,
                                  );
                                  if (idx >= 0) {
                                    actualSelectedIndex = idx;
                                  }
                                }
                              }

                              return _ListSectionWords(
                                items: unmatchedWords,
                                selectedIndex: actualSelectedIndex,
                                onTap: controller.selectWord,
                                onLongPress: (i) {
                                  if (i < unmatchedWords.length) {
                                    _showActionsSheet(word: unmatchedWords[i]);
                                  }
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              // Only show selection if the selected definition is not matched
                              int? actualSelectedIndex;
                              if (game.selectedDefIndex != null &&
                                  game.selectedDefIndex! <
                                      game.definitions.length) {
                                final selectedDef =
                                    game.definitions[game.selectedDefIndex!];
                                if (!game.matched.containsValue(selectedDef)) {
                                  final idx = unmatchedDefs.indexOf(
                                    selectedDef,
                                  );
                                  if (idx >= 0) {
                                    actualSelectedIndex = idx;
                                  }
                                }
                              }

                              return _ListSectionDefs(
                                items: unmatchedDefs,
                                selectedIndex: actualSelectedIndex,
                                onTap: controller.selectDefinition,
                                onLongPress: (i) {
                                  if (i < unmatchedDefs.length) {
                                    _showActionsSheet(
                                      definition: unmatchedDefs[i],
                                    );
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Complete Game'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () async {
                    if (!controller.isFinished()) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Match all pairs before completing'),
                        ),
                      );
                      return;
                    }
                    await _stopSpeaking();
                    if (!context.mounted) return;
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('🎉 Excellent Work!'),
                        content: Text(
                          'You matched all ${game.pairs.length} pairs in ${game.attempts} attempts!\n\nKeep practicing to improve your vocabulary.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Done'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      ref.read(progressByPackageProvider.notifier).update((
                        map,
                      ) {
                        final next = Map<String, Set<String>>.from(map);
                        final current = {...(next[myPackageKey] ?? <String>{})};
                        current.remove('matching');
                        if (current.isEmpty) {
                          next.remove(myPackageKey);
                        } else {
                          next[myPackageKey] = current;
                        }
                        return next;
                      });

                      ref.read(gameProvider.notifier).restartGame();

                      Navigator.of(context).pop();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showActionsSheet({Word? word, Definition? definition}) async {
    final String label = word?.text ?? definition?.text ?? '';
    final List<Sentence> sentences = word?.sentences ?? const <Sentence>[];
    final String example = sentences.isNotEmpty
        ? sentences.first.text
        : 'No example available.';

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.volume_up_outlined),
              title: const Text('Listen to pronunciation'),
              onTap: () async {
                Navigator.pop(ctx);
                await _speak(label);
              },
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('View example sentence'),
              onTap: () {
                Navigator.pop(ctx);
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Example Sentence'),
                    content: Text(example),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_all_outlined),
              title: const Text('Copy to clipboard'),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                await Clipboard.setData(ClipboardData(text: label));
                if (context.mounted) {
                  Navigator.pop(ctx);
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Copied to clipboard')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _speak(String text) async {
    if (text.trim().isEmpty) return;
    final tts = ref.read(ttsProvider);
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final langCode = isArabic ? 'ar-SA' : 'en-US';
    await tts.setLanguage(langCode);
    await tts.setVolume(1.0);
    await tts.setPitch(1.0);
    await tts.setSpeechRate(0.45);
    try {
      await tts.stop();
      await tts.speak(text);
    } catch (_) {}
  }

  Future<void> _stopSpeaking() async {
    final tts = ref.read(ttsProvider);
    try {
      await tts.stop();
    } catch (_) {}
  }
}

class _MatchedPairsSection extends StatelessWidget {
  const _MatchedPairsSection({required this.matched, required this.attempts});

  final Map<Word, Definition> matched;
  final int attempts;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                'Matched Pairs (${matched.length})',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.green.shade900,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.orange.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.touch_app,
                      size: 16,
                      color: Colors.orange.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Attempts: $attempts',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.orange.shade900,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: matched.entries.map((entry) {
              return MatchedPairChip(
                word: entry.key.text,
                definition: entry.value.text,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ListSectionWords extends StatelessWidget {
  const _ListSectionWords({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    required this.onLongPress,
  });

  final List<Word> items;
  final int? selectedIndex;
  final void Function(int) onTap;
  final void Function(int) onLongPress;

  @override
  Widget build(BuildContext context) {
    return ListSection<Word>(
      title: 'Words',
      items: items,
      isSelected: (i) => i == selectedIndex,
      labelOf: (w) => w.text,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

class _ListSectionDefs extends StatelessWidget {
  const _ListSectionDefs({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    required this.onLongPress,
  });

  final List<Definition> items;
  final int? selectedIndex;
  final void Function(int) onTap;
  final void Function(int) onLongPress;

  @override
  Widget build(BuildContext context) {
    return ListSection<Definition>(
      title: 'Definitions',
      items: items,
      isSelected: (i) => i == selectedIndex,
      labelOf: (d) => d.text,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
