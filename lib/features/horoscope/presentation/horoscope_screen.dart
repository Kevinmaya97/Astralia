import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/utils/astral_math.dart';
import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/features/ads/data/ad_service.dart';
import 'package:astralia/features/horoscope/data/horoscope_repository.dart';
import 'package:astralia/features/ads/presentation/native_ad_slot.dart';
import 'package:astralia/features/numerology/data/numerology_repository.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:astralia/shared/models/zodiac_sign.dart';
import 'package:astralia/shared/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class HoroscopeScreen extends ConsumerStatefulWidget {
  const HoroscopeScreen({super.key});

  @override
  ConsumerState<HoroscopeScreen> createState() => _HoroscopeScreenState();
}

class _HoroscopeScreenState extends ConsumerState<HoroscopeScreen> {
  ZodiacSign? _selectedSign;
  HoroscopeCategory _category = HoroscopeCategory.daily;
  String? _unlockedKey;
  bool _unlocking = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sign =
        _selectedSign ?? ref.watch(profileProvider).sign ?? ZodiacSign.aries;
    final content = ref.watch(horoscopeContentProvider(l.localeName));
    final now = DateTime.now();
    final readingKey = '${dayKey(now)}:${sign.index}:${_category.name}';
    final unlocked = _unlockedKey == readingKey;
    final numerology = unlocked
        ? ref.watch(numerologyContentProvider(l.localeName))
        : null;
    final categoryLabels = [
      l.dailyHoroscope,
      l.weeklyHoroscope,
      l.monthlyHoroscope,
      l.loveHoroscope,
      l.workHoroscope,
      l.moneyHoroscope,
      l.wellbeing,
    ];
    return SectionFrame(
      title: l.horoscope,
      subtitle: l.horoscopeIntro,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<ZodiacSign>(
            initialValue: sign,
            decoration: InputDecoration(labelText: l.zodiacSign),
            items: ZodiacSign.values
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text('${item.symbol} ${item.name(l.localeName)}'),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _selectedSign = value),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final category in HoroscopeCategory.values)
                FilterChip(
                  label: Text(categoryLabels[category.index]),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                ),
            ],
          ),
          const SizedBox(height: 20),
          content.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Text(l.contentLoadError),
            data: (data) {
              final reading = data.reading(sign, _category, now);
              final facetLabels = {
                HoroscopeFacet.relationships: l.relationshipsFacet,
                HoroscopeFacet.work: l.workHoroscope,
                HoroscopeFacet.resources: l.moneyHoroscope,
                HoroscopeFacet.wellbeing: l.wellbeing,
                HoroscopeFacet.growth: l.growthFacet,
              };
              final facetIcons = {
                HoroscopeFacet.relationships: Icons.favorite_border,
                HoroscopeFacet.work: Icons.work_outline,
                HoroscopeFacet.resources: Icons.savings_outlined,
                HoroscopeFacet.wellbeing: Icons.spa_outlined,
                HoroscopeFacet.growth: Icons.auto_awesome_outlined,
              };
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              sign.symbol,
                              style: const TextStyle(
                                fontSize: 76,
                                color: AppColors.goldLight,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: Text(
                              sign.name(l.localeName),
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            data.signs[sign.index],
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(height: 1.55),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${l.strengths}: ${data.strengths[sign.index]}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            categoryLabels[_category.index],
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            reading.text,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(height: 1.6),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            '${l.reflectionTip}: ${reading.advice}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.goldLight),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 8,
                            children: [
                              Chip(
                                label: Text(
                                  '${l.symbolicColor}: ${reading.color}',
                                ),
                              ),
                              Chip(
                                label: Text(
                                  '${l.symbolicNumber}: ${reading.number}',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.horoscopeFacets,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  for (final facet in HoroscopeFacet.values)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  facetIcons[facet],
                                  color: AppColors.goldLight,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    facetLabels[facet]!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              reading.facets[facet]!,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(height: 1.55),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  if (!unlocked)
                    ValueListenableBuilder<bool>(
                      valueListenable: AdService.instance.canLoadAds,
                      builder: (context, adsReady, child) => FilledButton.icon(
                        onPressed: _unlocking
                            ? null
                            : () async {
                                setState(() => _unlocking = true);
                                final result = await AdService.instance
                                    .showRewarded();
                                if (!mounted) return;
                                setState(() {
                                  _unlocking = false;
                                  if (result != RewardResult.dismissed) {
                                    _unlockedKey = readingKey;
                                  }
                                });
                              },
                        icon: const Icon(Icons.auto_stories_outlined),
                        label: Text(
                          adsReady && AdUnits.rewarded.isNotEmpty
                              ? l.unlockHoroscopeExtras
                              : l.openHoroscopeExtras,
                        ),
                      ),
                    ),
                  if (unlocked) ...[
                    Text(
                      l.extendedHoroscope,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (
                              var index = 0;
                              index < reading.expanded.length;
                              index++
                            ) ...[
                              if (index > 0) const SizedBox(height: 16),
                              Text(
                                reading.expanded[index],
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(height: 1.6),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l.symbolicNumbersTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    if (numerology != null)
                      numerology.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, stack) => Text(l.contentLoadError),
                        data: (meanings) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final number in symbolicNumbersForDay(
                              sign,
                              now,
                            ))
                              Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.violet,
                                    child: Text('$number'),
                                  ),
                                  title: Text('${l.symbolicNumber} $number'),
                                  subtitle: Text(meaningFor(meanings, number)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    Text(
                      l.symbolicNumbersDisclaimer,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.muted),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const NativeAdSlot(),
                  Text(
                    l.entertainmentNotice,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.muted),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
