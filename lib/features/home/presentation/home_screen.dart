import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/utils/astral_math.dart';
import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/features/horoscope/data/horoscope_repository.dart';
import 'package:astralia/features/ads/presentation/native_ad_slot.dart';
import 'package:astralia/features/tarot/data/tarot_repository.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:astralia/shared/models/zodiac_sign.dart';
import 'package:astralia/shared/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final sign = profile.sign;
    final now = DateTime.now();
    final horoscope = ref.watch(horoscopeContentProvider(l.localeName));
    final tarot = ref.watch(tarotDeckProvider(l.localeName));
    final moon = MoonPhase.at(now);
    final number = profile.birthDate == null
        ? stableIndex(dayKey(now), 9) + 1
        : personalDayNumber(profile.birthDate!, now);
    return SectionFrame(
      title: profile.name.isEmpty ? l.welcome : l.greetingName(profile.name),
      subtitle: DateFormat.yMMMMEEEEd(l.localeName).format(now),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.gold.withValues(alpha: .6)),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.violetDeep, AppColors.surface],
              ),
            ),
            child: Column(
              children: [
                Text(
                  sign?.symbol ?? '✦',
                  style: const TextStyle(
                    fontSize: 84,
                    color: AppColors.goldLight,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sign?.name(l.localeName) ?? l.chooseSign,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  sign == null
                      ? l.horoscopeTeaser
                      : horoscope.when(
                          loading: () => l.dailyHoroscopeDetail,
                          error: (error, stack) => l.contentLoadError,
                          data: (content) => content
                              .reading(sign, HoroscopeCategory.daily, now)
                              .text,
                        ),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.text, height: 1.55),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => context.go('/horoscope'),
                  icon: const Icon(Icons.stars_outlined),
                  label: Text(l.dailyHoroscope),
                ),
              ],
            ),
          ),
          const NativeAdSlot(),
          const SizedBox(height: 28),
          Text(l.explore, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          CosmicTile(
            icon: Icons.style_rounded,
            title: l.cardOfTheDay,
            subtitle: tarot.when(
              loading: () => l.cardOfTheDayDetail,
              error: (error, stack) => l.contentLoadError,
              data: (deck) => deck.dailyCard(now).name,
            ),
            onTap: () => context.push('/tarot/reading/daily'),
          ),
          CosmicTile(
            icon: Icons.favorite_border,
            title: l.loveReading,
            subtitle: l.loveReadingDetail,
            onTap: () => context.push('/tarot/reading/love'),
          ),
          CosmicTile(
            icon: Icons.work_outline,
            title: l.workReading,
            subtitle: l.workReadingDetail,
            onTap: () => context.push('/tarot/reading/work'),
          ),
          CosmicTile(
            icon: Icons.savings_outlined,
            title: l.moneyReading,
            subtitle: l.moneyReadingDetail,
            onTap: () => context.push('/tarot/reading/money'),
          ),
          CosmicTile(
            icon: Icons.favorite_outline,
            title: l.compatibility,
            subtitle: l.compatibilityDetail,
            onTap: () => context.push('/universe/compatibility'),
          ),
          CosmicTile(
            icon: Icons.nights_stay_outlined,
            title: l.moonCalendar,
            subtitle:
                '${l.approxIllumination}: ${(moon.illumination * 100).round()}%',
            onTap: () => context.push('/universe/moon'),
          ),
          CosmicTile(
            icon: Icons.numbers,
            title: l.numberOfDay,
            subtitle: '$number · ${l.numerologyDetail}',
            onTap: () => context.push('/universe/numerology'),
          ),
          CosmicTile(
            icon: Icons.edit_note,
            title: l.dailyReflection,
            subtitle: horoscope.when(
              loading: () => l.reflectionTip,
              error: (error, stack) => l.contentLoadError,
              data: (content) => content
                  .reading(
                    sign ?? ZodiacSign.aries,
                    HoroscopeCategory.wellbeing,
                    now,
                  )
                  .advice,
            ),
            onTap: () => context.push('/journal'),
          ),
          const SizedBox(height: 10),
          Text(
            l.entertainmentNotice,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
