import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:kalimati/core/entities/resource.dart';
import 'package:kalimati/core/entities/learning_package.dart';
import 'package:kalimati/core/entities/enum/resource_type.dart';
import 'package:kalimati/core/providers/selected_package_provider.dart';

final _ttsProvider = Provider((ref) => FlutterTts());

class FlashCardsScreen extends ConsumerStatefulWidget {
  const FlashCardsScreen({super.key});

  @override
  ConsumerState<FlashCardsScreen> createState() => _FlashCardsScreenState();
}

class _FlashCardsScreenState extends ConsumerState<FlashCardsScreen> {
  late FlutterTts _tts;
  List<_CardVM> _cards = [];
  int _index = 0;
  bool _front = true;
  String? _lastPackageId;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(_ttsProvider);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pkg = ref.watch(selectedPackageProvider);

    if (pkg == null) {
      return const Scaffold(body: Center(child: Text('No package selected')));
    }

    // only rebuild cards when the package changes or is first loaded
    if (_cards.isEmpty || pkg.packageId != _lastPackageId) {
      _lastPackageId = pkg.packageId;
      _cards = _buildCards(pkg);
    }

    if (_cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Flash Cards')),
        body: const Center(
          child: Text('No words available or package not hydrated'),
        ),
      );
    }

    final card = _cards[_index];

    return Scaffold(
      appBar: AppBar(title: Text(pkg.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_index + 1} / ${_cards.length}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up),
                  onPressed: () async {
                    await _tts.setSpeechRate(0.45);
                    await _tts.speak(card.word);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GestureDetector(
                onTap: _flip,
                child: IndexedStack(
                  index: _front ? 0 : 1,
                  children: [
                    _FrontCard(vm: card),
                    _BackCard(vm: card),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton.filledTonal(
                  onPressed: _prev,
                  icon: const Icon(Icons.chevron_left),
                ),
                FilledButton(
                  onPressed: _flip,
                  child: Text(_front ? 'Show Answer' : 'Show Word'),
                ),
                IconButton.filledTonal(
                  onPressed: _next,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= BUILD CARDS =================

  List<_CardVM> _buildCards(LearningPackage pkg) {
    final cards = <_CardVM>[];

    for (final w in pkg.words) {
      // Collect resources from all sentences and deduplicate by URL
      final seenUrls = <String>{};
      final media = <Resource>[];

      for (final sentence in w.sentences) {
        for (final r in sentence.resources) {
          final url = r.url.trim();
          if (url.isNotEmpty && !seenUrls.contains(url)) {
            seenUrls.add(url);
            media.add(r);
          }
        }
      }

      cards.add(
        _CardVM(
          word: w.text,
          definition: w.definitions.isNotEmpty ? w.definitions.first.text : '',
          example: w.sentences.isNotEmpty ? w.sentences.first.text : null,
          mediaList: media,
        ),
      );
    }

    return cards;
  }

  // ================= CARD NAVIGATION =================

  void _flip() {
    setState(() => _front = !_front);
  }

  void _next() {
    setState(() {
      _front = true;
      _index = (_index + 1) % _cards.length;
    });
  }

  void _prev() {
    setState(() {
      _front = true;
      _index = (_index - 1) < 0 ? _cards.length - 1 : _index - 1;
    });
  }
}

class _CardVM {
  final String word;
  final String definition;
  final String? example;
  final List<Resource> mediaList;
  const _CardVM({
    required this.word,
    required this.definition,
    this.example,
    required this.mediaList,
  });
}

// ================= FRONT CARD =================

class _FrontCard extends StatelessWidget {
  final _CardVM vm;
  const _FrontCard({required this.vm});
  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      child: Center(
        child: Text(
          vm.word,
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ================= BACK CARD =================

class _BackCard extends StatelessWidget {
  final _CardVM vm;
  const _BackCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Definition',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              vm.definition.isEmpty ? '(no definition)' : vm.definition,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (vm.example != null && vm.example!.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Example',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(vm.example!, style: Theme.of(context).textTheme.bodyLarge),
            ],
            if (vm.mediaList.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Resources',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...vm.mediaList.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ResourceWidget(key: ValueKey(r.url), resource: r),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ================= RESOURCE DISPLAY =================

class _CardFrame extends StatelessWidget {
  final Widget child;
  const _CardFrame({required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ResourceWidget extends StatefulWidget {
  final Resource resource;
  const _ResourceWidget({super.key, required this.resource});
  @override
  State<_ResourceWidget> createState() => _ResourceWidgetState();
}

class _ResourceWidgetState extends State<_ResourceWidget> {
  Player? _player;
  VideoController? _videoController;
  bool _videoError = false;

  @override
  void initState() {
    super.initState();
    if (widget.resource.type == ResourceType.video) {
      _initializeVideo();
    }
  }

  void _initializeVideo() {
    final url = widget.resource.url.trim();
    if (url.isEmpty) {
      setState(() => _videoError = true);
      return;
    }

    try {
      debugPrint('🎬 Video: $url');
      _player = Player();
      _videoController = VideoController(_player!);
      _player!.open(Media(url));
      _player!.setPlaylistMode(PlaylistMode.loop);
    } catch (e) {
      debugPrint('❌ Video error: $e');
      setState(() => _videoError = true);
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.resource.url.trim();

    switch (widget.resource.type) {
      case ResourceType.photo:
        return _NetworkImageWidget(url: url);

      case ResourceType.video:
        if (_videoError || _videoController == null) {
          return Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(Icons.videocam_off, size: 48, color: Colors.grey),
            ),
          );
        }
        return GestureDetector(
          onTap: () {}, // Absorb tap events to prevent card flip
          behavior: HitTestBehavior.opaque,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 300,
              child: Video(
                controller: _videoController!,
                controls: MaterialVideoControls,
              ),
            ),
          ),
        );

      case ResourceType.website:
        return GestureDetector(
          onTap: () {
            Clipboard.setData(ClipboardData(text: url));
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('URL copied')));
          },
          behavior: HitTestBehavior.opaque,
          child: Text(
            url,
            style: const TextStyle(
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

class _NetworkImageWidget extends StatelessWidget {
  final String url;
  const _NetworkImageWidget({required this.url});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        url,
        height: 200,
        width: double.infinity,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (context, error, trace) {
          return Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
            ),
          );
        },
      ),
    );
  }
}
