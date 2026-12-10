import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/features/ads/data/ad_service.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:astralia/shared/providers/preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class TarotScreen extends ConsumerWidget {
  const TarotScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final modes = <(String, String, String, IconData)>[
      ('daily', l.cardOfTheDay, l.cardOfTheDayDetail, Icons.auto_awesome),
      ('love', l.loveReading, l.loveReadingDetail, Icons.favorite_border),
      ('work', l.workReading, l.workReadingDetail, Icons.work_outline),
      ('money', l.moneyReading, l.moneyReadingDetail, Icons.savings_outlined),
      (
        'three',
        l.threeCardReading,
        l.threeCardReadingDetail,
        Icons.layers_outlined,
      ),
      (
        'five',
        l.fiveCardReading,
        l.fiveCardReadingDetail,
        Icons.view_carousel_outlined,
      ),
      ('celtic', l.celticCross, l.celticCrossDetail, Icons.grid_view_outlined),
      ('decision', l.decisionReading, l.decisionReadingDetail, Icons.alt_route),
      ('custom', l.customReading, l.customReadingDetail, Icons.tune),
    ];
    return SectionFrame(
      title: l.tarot,
      subtitle: l.tarotIntro,
      child: Column(
        children: [
          for (final mode in modes)
            CosmicTile(
              icon: mode.$4,
              title: mode.$2,
              subtitle: mode.$3,
              onTap: () async {
                await context.push('/tarot/reading/${mode.$1}');
                if (context.mounted) {
                  await AdService.instance.maybeShowInterstitial(
                    ref.read(preferencesProvider),
                  );
                }
              },
            ),
        ],
      ),
    );
  }
}
