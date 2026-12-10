import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/utils/astral_math.dart';
import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/features/ads/presentation/native_ad_slot.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:astralia/shared/models/zodiac_sign.dart';
import 'package:astralia/shared/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CompatibilityScreen extends ConsumerStatefulWidget {
  const CompatibilityScreen({super.key});
  @override
  ConsumerState<CompatibilityScreen> createState() =>
      _CompatibilityScreenState();
}

class _CompatibilityScreenState extends ConsumerState<CompatibilityScreen> {
  ZodiacSign? _first;
  ZodiacSign _second = ZodiacSign.libra;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final first = _first ?? ref.watch(profileProvider).sign ?? ZodiacSign.aries;
    final score = CompatibilityScore.forSigns(first, _second);
    return Scaffold(
      appBar: AppBar(title: Text(l.compatibility)),
      body: SectionFrame(
        title: l.compatibility,
        subtitle: l.compatibilityIntro,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _signPicker(
              l.firstSign,
              first,
              l,
              (sign) => setState(() => _first = sign),
            ),
            const SizedBox(height: 12),
            _signPicker(
              l.secondSign,
              _second,
              l,
              (sign) => setState(() => _second = sign),
            ),
            const SizedBox(height: 20),
            const NativeAdSlot(),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      '${first.symbol}  ✦  ${_second.symbol}',
                      style: const TextStyle(
                        fontSize: 45,
                        color: AppColors.goldLight,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _scoreRing(l.overall, score.overall, large: true),
                    const SizedBox(height: 14),
                    Text(
                      first.element == _second.element
                          ? l.sameElementReflection
                          : l.differentElementReflection,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 18,
              runSpacing: 18,
              children: [
                _scoreRing(l.loveHoroscope, score.love),
                _scoreRing(l.friendship, score.friendship),
                _scoreRing(l.communication, score.communication),
                _scoreRing(l.workHoroscope, score.work),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.reflectionTip,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.compatibilityAdvice,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l.compatibilityDisclaimer,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _signPicker(
    String label,
    ZodiacSign value,
    AppLocalizations l,
    ValueChanged<ZodiacSign> onChanged,
  ) => DropdownButtonFormField<ZodiacSign>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: ZodiacSign.values
        .map(
          (sign) => DropdownMenuItem(
            value: sign,
            child: Text('${sign.symbol} ${sign.name(l.localeName)}'),
          ),
        )
        .toList(),
    onChanged: (sign) {
      if (sign != null) onChanged(sign);
    },
  );

  Widget _scoreRing(String label, int value, {bool large = false}) => SizedBox(
    width: large ? 150 : 116,
    child: Column(
      children: [
        SizedBox(
          width: large ? 120 : 82,
          height: large ? 120 : 82,
          child: Stack(
            alignment: Alignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: value / 100),
                duration: const Duration(milliseconds: 700),
                builder: (context, progress, child) =>
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: large ? 9 : 7,
                      color: AppColors.goldLight,
                      backgroundColor: AppColors.violetDeep,
                    ),
              ),
              Text(
                '$value%',
                style: TextStyle(
                  fontSize: large ? 26 : 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(label, textAlign: TextAlign.center),
      ],
    ),
  );
}
