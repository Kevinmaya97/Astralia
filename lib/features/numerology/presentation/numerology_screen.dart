import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/utils/astral_math.dart';
import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/features/numerology/data/numerology_repository.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:astralia/shared/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class NumerologyScreen extends ConsumerStatefulWidget {
  const NumerologyScreen({super.key});
  @override
  ConsumerState<NumerologyScreen> createState() => _NumerologyScreenState();
}

class _NumerologyScreenState extends ConsumerState<NumerologyScreen> {
  DateTime? _birth;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final birth = _birth ?? ref.watch(profileProvider).birthDate;
    final meanings = ref.watch(numerologyContentProvider(l.localeName));
    return Scaffold(
      appBar: AppBar(title: Text(l.numerology)),
      body: SectionFrame(
        title: l.numerology,
        subtitle: l.numerologyIntro,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: birth ?? DateTime(2000),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _birth = picked);
              },
              icon: const Icon(Icons.cake_outlined),
              label: Text(
                birth == null
                    ? l.chooseBirthDate
                    : DateFormat.yMMMd(l.localeName).format(birth),
              ),
            ),
            const SizedBox(height: 20),
            if (birth != null)
              meanings.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text(l.contentLoadError),
                data: (data) {
                  final today = DateTime.now();
                  return Column(
                    children: [
                      _numberTile(
                        context,
                        l.lifePath,
                        lifePathNumber(birth),
                        meaningFor(data, lifePathNumber(birth)),
                      ),
                      _numberTile(
                        context,
                        l.personalYear,
                        personalYearNumber(birth, today),
                        meaningFor(data, personalYearNumber(birth, today)),
                      ),
                      _numberTile(
                        context,
                        l.personalDay,
                        personalDayNumber(birth, today),
                        meaningFor(data, personalDayNumber(birth, today)),
                      ),
                    ],
                  );
                },
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.howCalculated,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.numerologyMethod,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l.entertainmentNotice,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberTile(
    BuildContext context,
    String title,
    int number,
    String meaning,
  ) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.violetDeep,
            child: Text(
              '$number',
              style: const TextStyle(color: AppColors.goldLight, fontSize: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  meaning,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
