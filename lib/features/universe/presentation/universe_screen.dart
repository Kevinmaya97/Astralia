import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class UniverseScreen extends StatelessWidget {
  const UniverseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SectionFrame(
      title: l.universe,
      subtitle: l.universeIntro,
      child: Column(
        children: [
          CosmicTile(
            icon: Icons.nights_stay_outlined,
            title: l.moonCalendar,
            subtitle: l.moonCalendarDetail,
            onTap: () => context.push('/universe/moon'),
          ),
          CosmicTile(
            icon: Icons.numbers_outlined,
            title: l.numerology,
            subtitle: l.numerologyDetail,
            onTap: () => context.push('/universe/numerology'),
          ),
          CosmicTile(
            icon: Icons.favorite_outline,
            title: l.compatibility,
            subtitle: l.compatibilityDetail,
            onTap: () => context.push('/universe/compatibility'),
          ),
          CosmicTile(
            icon: Icons.public_outlined,
            title: l.birthChart,
            subtitle: l.birthChartDetail,
            onTap: () => context.push('/universe/birth-chart'),
          ),
        ],
      ),
    );
  }
}
