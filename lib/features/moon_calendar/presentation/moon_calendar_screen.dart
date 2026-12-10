import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/utils/astral_math.dart';
import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class MoonCalendarScreen extends StatefulWidget {
  const MoonCalendarScreen({super.key});
  @override
  State<MoonCalendarScreen> createState() => _MoonCalendarScreenState();
}

class _MoonCalendarScreenState extends State<MoonCalendarScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final phase = MoonPhase.at(now);
    final phaseNames = [
      l.newMoon,
      l.waxingCrescent,
      l.firstQuarter,
      l.waxingGibbous,
      l.fullMoon,
      l.waningGibbous,
      l.lastQuarter,
      l.waningCrescent,
    ];
    const glyphs = ['●', '☽', '◐', '◕', '○', '◕', '◑', '☾'];
    final offset = _month.weekday - 1;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    return Scaffold(
      appBar: AppBar(title: Text(l.moonCalendar)),
      body: SectionFrame(
        title: l.moonCalendar,
        subtitle: l.moonIntro,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Text(
                      glyphs[phase.phaseIndex],
                      style: const TextStyle(
                        fontSize: 82,
                        color: AppColors.goldLight,
                      ),
                    ),
                    Text(
                      phaseNames[phase.phaseIndex],
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${l.approxIllumination}: ${(phase.illumination * 100).round()}%',
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${l.nextFullMoon}: ${DateFormat.yMMMd(l.localeName).format(phase.nextFull)}',
                    ),
                    Text(
                      '${l.nextNewMoon}: ${DateFormat.yMMMd(l.localeName).format(phase.nextNew)}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: l.previousMonth,
                  onPressed: () => setState(
                    () => _month = DateTime(_month.year, _month.month - 1),
                  ),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  DateFormat.yMMMM(l.localeName).format(_month),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  tooltip: l.nextMonth,
                  onPressed: () => setState(
                    () => _month = DateTime(_month.year, _month.month + 1),
                  ),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Row(
              children: List.generate(
                7,
                (index) => Expanded(
                  child: Center(
                    child: Text(
                      DateFormat.E(l.localeName)
                          .format(DateTime(2024, 1, 1 + index))
                          .substring(0, 2),
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ((offset + days + 6) ~/ 7) * 7,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: .82,
              ),
              itemBuilder: (context, index) {
                final day = index - offset + 1;
                if (day < 1 || day > days) return const SizedBox.shrink();
                final date = DateTime(_month.year, _month.month, day, 12);
                final p = MoonPhase.at(date);
                final isToday =
                    date.year == now.year &&
                    date.month == now.month &&
                    date.day == now.day;
                return Semantics(
                  label: '$day, ${phaseNames[p.phaseIndex]}',
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: isToday ? AppColors.violetDeep : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: isToday
                          ? Border.all(color: AppColors.gold)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('$day', style: const TextStyle(fontSize: 11)),
                        Text(
                          glyphs[p.phaseIndex],
                          style: const TextStyle(
                            fontSize: 18,
                            color: AppColors.goldLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Text(
              l.moonApproximation,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
