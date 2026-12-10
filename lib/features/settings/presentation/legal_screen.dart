import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({required this.terms, super.key});
  final bool terms;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = terms ? l.terms : l.privacyPolicy;
    final paragraphs = terms
        ? [l.termsText1, l.termsText2, l.termsText3, l.termsText4]
        : [l.privacyText1, l.privacyText2, l.privacyText3, l.privacyText4];
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SectionFrame(
        title: title,
        subtitle: 'Nova Force Developers',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final paragraph in paragraphs)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    paragraph,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(height: 1.55, color: AppColors.text),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
