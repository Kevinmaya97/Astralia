import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/widgets/cosmic_background.dart';
import 'package:astralia/core/utils/astral_math.dart';
import 'package:astralia/features/journal/data/journal_repository.dart';
import 'package:astralia/features/ads/data/ad_service.dart';
import 'package:astralia/features/tarot/data/tarot_repository.dart';
import 'package:astralia/features/tarot/presentation/tarot_card_visual.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class TarotReadingScreen extends ConsumerStatefulWidget {
  const TarotReadingScreen({required this.mode, super.key});
  final String mode;

  @override
  ConsumerState<TarotReadingScreen> createState() => _TarotReadingScreenState();
}

class _TarotReadingScreenState extends ConsumerState<TarotReadingScreen> {
  final _shareKey = GlobalKey();
  final _random = math.Random();
  List<int> _order = [];
  final List<({int id, bool reversed})> _chosen = [];
  final Set<int> _revealed = {};
  bool _started = false;
  bool _saved = false;
  bool _extended = false;
  int _customCount = 3;

  int get _target => switch (widget.mode) {
    'daily' => 1,
    'decision' => 2,
    'five' => 5,
    'celtic' => 10,
    'custom' => _customCount,
    _ => 3,
  };

  String _title(AppLocalizations l) => switch (widget.mode) {
    'daily' => l.cardOfTheDay,
    'love' => l.loveReading,
    'work' => l.workReading,
    'money' => l.moneyReading,
    'five' => l.fiveCardReading,
    'celtic' => l.celticCross,
    'decision' => l.decisionReading,
    'custom' => l.customReading,
    _ => l.threeCardReading,
  };

  void _start(TarotDeck deck) {
    if (widget.mode == 'daily') {
      final card = deck.dailyCard(DateTime.now());
      _chosen.add((
        id: card.id,
        reversed: stableIndex('${dayKey(DateTime.now())}:reversed', 2) == 1,
      ));
    } else {
      _order = List.generate(deck.cards.length, (index) => index)
        ..shuffle(_random);
    }
    setState(() => _started = true);
  }

  void _pick(int id) {
    if (_chosen.length >= _target || _chosen.any((item) => item.id == id)) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _chosen.add((id: id, reversed: _random.nextBool())));
  }

  String _interpretation(
    AppLocalizations l,
    TarotCardData card,
    bool reversed,
  ) {
    final general = reversed
        ? l.cardReversed(card.theme)
        : l.cardGeneral(card.theme);
    final focus = switch (widget.mode) {
      'love' => l.cardLove(card.theme),
      'work' => l.cardWork(card.theme),
      'money' => l.cardMoney(card.theme),
      _ => l.cardAdvice(card.theme),
    };
    return '$general\n\n$focus';
  }

  Future<void> _save(AppLocalizations l, TarotDeck deck) async {
    final text = _chosen
        .map((item) {
          final card = deck.cards[item.id];
          return '${card.name}${item.reversed ? ' (${l.reversed})' : ''}: ${_interpretation(l, card, item.reversed)}';
        })
        .join('\n\n');
    await ref
        .read(journalProvider.notifier)
        .add(
          type: 'tarot',
          title: _title(l),
          text: text,
          cardIds: _chosen.map((item) => item.id).toList(),
        );
    AdService.instance.markActivityComplete();
    if (mounted) {
      setState(() => _saved = true);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.savedToJournal)));
    }
  }

  Future<void> _share(AppLocalizations l) async {
    final shareContext = _shareKey.currentContext;
    if (shareContext == null) return;
    await Scrollable.ensureVisible(
      shareContext,
      duration: const Duration(milliseconds: 250),
    );
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        _shareKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) return;
    final file = File(
      '${(await getTemporaryDirectory()).path}/astralia-reading.png',
    );
    await file.writeAsBytes(data.buffer.asUint8List());
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: '${_title(l)} · Astralia'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final deck = ref.watch(tarotDeckProvider(l.localeName));
    ref.watch(journalProvider);
    return Scaffold(
      appBar: AppBar(title: Text(_title(l))),
      body: CosmicBackground(
        child: SafeArea(
          child: deck.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text(l.contentLoadError)),
            data: (data) => ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(
                  l.tarotInstruction,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: AppColors.muted),
                ),
                if (!_started) ...[
                  const SizedBox(height: 24),
                  Center(
                    child: SizedBox(
                      width: 180,
                      child: TarotCardVisual(
                        card: data.cards[0],
                        faceUp: false,
                      ),
                    ),
                  ),
                  if (widget.mode == 'custom') ...[
                    const SizedBox(height: 20),
                    Text(
                      '${l.cardCount}: $_customCount',
                      textAlign: TextAlign.center,
                    ),
                    Slider(
                      value: _customCount.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      onChanged: (value) =>
                          setState(() => _customCount = value.round()),
                    ),
                  ],
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () => _start(data),
                    icon: const Icon(Icons.shuffle),
                    label: Text(
                      widget.mode == 'daily' ? l.revealCard : l.shuffleDeck,
                    ),
                  ),
                ] else if (_chosen.length < _target) ...[
                  const SizedBox(height: 14),
                  Text(
                    '${l.cardsSelected}: ${_chosen.length}/$_target',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 18,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 2 / 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemBuilder: (context, index) {
                      final id = _order[index];
                      final selected = _chosen.any((item) => item.id == id);
                      return Opacity(
                        opacity: selected ? .35 : 1,
                        child: InkWell(
                          onTap: selected ? null : () => _pick(id),
                          child: TarotCardVisual(
                            card: data.cards[id],
                            faceUp: false,
                          ),
                        ),
                      );
                    },
                  ),
                ] else ...[
                  const SizedBox(height: 18),
                  RepaintBoundary(
                    key: _shareKey,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.gold),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'ASTRALIA',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: AppColors.goldLight,
                                  letterSpacing: 3,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _title(l),
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (
                                var index = 0;
                                index < _chosen.length;
                                index++
                              )
                                SizedBox(
                                  width: 100,
                                  child: Column(
                                    children: [
                                      _FlipCard(
                                        card: data.cards[_chosen[index].id],
                                        reversed: _chosen[index].reversed,
                                        revealed: _revealed.contains(index),
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          setState(() => _revealed.add(index));
                                        },
                                      ),
                                      if (_revealed.contains(index)) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          data.cards[_chosen[index].id].name,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (var index = 0; index < _chosen.length; index++)
                    if (_revealed.contains(index))
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      data.cards[_chosen[index].id].name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l.favorite,
                                    onPressed: () => ref
                                        .read(journalProvider.notifier)
                                        .toggleFavorite(_chosen[index].id),
                                    icon: Icon(
                                      ref
                                              .read(journalProvider.notifier)
                                              .isFavorite(_chosen[index].id)
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                    ),
                                  ),
                                ],
                              ),
                              if (_chosen[index].reversed)
                                Text(
                                  l.reversed,
                                  style: const TextStyle(
                                    color: AppColors.goldLight,
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Text(
                                _interpretation(
                                  l,
                                  data.cards[_chosen[index].id],
                                  _chosen[index].reversed,
                                ),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                  if (_revealed.length == _chosen.length) ...[
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _saved ? null : () => _save(l, data),
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: Text(l.saveReading),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _share(l),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l.shareReading),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _extended
                          ? null
                          : () async {
                              final result = await AdService.instance
                                  .showRewarded();
                              if (result != RewardResult.dismissed && mounted) {
                                setState(() => _extended = true);
                              }
                            },
                      icon: const Icon(Icons.play_circle_outline),
                      label: Text(l.extendedReflection),
                    ),
                    if (_extended) ...[
                      const SizedBox(height: 14),
                      Text(
                        l.extendedHoroscope,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      for (final item in _chosen)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data.cards[item.id].name,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  [
                                    item.reversed
                                        ? l.cardReversed(
                                            data.cards[item.id].theme,
                                          )
                                        : l.cardGeneral(
                                            data.cards[item.id].theme,
                                          ),
                                    l.cardLove(data.cards[item.id].theme),
                                    l.cardWork(data.cards[item.id].theme),
                                    l.cardMoney(data.cards[item.id].theme),
                                    l.cardAdvice(data.cards[item.id].theme),
                                  ].join('\n\n'),
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(height: 1.55),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            l.extendedReflectionText(
                              data.cards[_chosen.first.id].theme,
                            ),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(height: 1.6),
                          ),
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 14),
                  Text(
                    l.entertainmentNotice,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.muted),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.card,
    required this.reversed,
    required this.revealed,
    required this.onTap,
  });
  final TarotCardData card;
  final bool reversed;
  final bool revealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: revealed ? null : onTap,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: revealed ? 1 : 0),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        final front = value >= .5;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, .001)
            ..rotateY(math.pi * value),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..rotateY(front ? math.pi : 0),
            child: TarotCardVisual(
              card: card,
              faceUp: front,
              reversed: reversed,
            ),
          ),
        );
      },
    ),
  );
}
