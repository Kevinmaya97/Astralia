import 'dart:io';

import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/features/journal/data/journal_repository.dart';
import 'package:astralia/features/tarot/data/tarot_repository.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class JournalScreen extends ConsumerWidget {
  const JournalScreen({super.key});

  Future<void> _addNote(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
  ) async {
    var draft = '';
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.newReflection),
        content: TextField(
          onChanged: (value) => draft = value,
          autofocus: true,
          maxLines: 5,
          maxLength: 2000,
          decoration: InputDecoration(hintText: l.writeReflection),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, draft.trim()),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (context.mounted && text != null && text.isNotEmpty) {
      await ref
          .read(journalProvider.notifier)
          .add(type: 'note', title: l.newReflection, text: text);
    }
  }

  Future<void> _export(WidgetRef ref) async {
    final file = File(
      '${(await getTemporaryDirectory()).path}/astralia-journal.json',
    );
    await file.writeAsString(ref.read(journalProvider.notifier).exportJson());
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final entries = ref.watch(journalProvider);
    final favorites = ref.read(journalProvider.notifier).favoriteCardIds;
    final deck = ref.watch(tarotDeckProvider(l.localeName));
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final days = DateTime(now.year, now.month + 1, 0).day;
    final offset = firstDay.weekday - 1;
    final activeDays = entries
        .where(
          (entry) =>
              entry.createdAt.year == now.year &&
              entry.createdAt.month == now.month,
        )
        .map((entry) => entry.createdAt.day)
        .toSet();
    return Scaffold(
      appBar: AppBar(title: Text(l.journal)),
      body: SectionFrame(
        title: l.journal,
        subtitle: l.journalIntro,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: () => _addNote(context, ref, l),
              icon: const Icon(Icons.edit_note),
              label: Text(l.newReflection),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _export(ref),
              icon: const Icon(Icons.ios_share),
              label: Text(l.exportData),
            ),
            const SizedBox(height: 20),
            Text(
              l.activityCalendar,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text(DateFormat.yMMMM(l.localeName).format(now)),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: ((offset + days + 6) ~/ 7) * 7,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            childAspectRatio: 1.2,
                          ),
                      itemBuilder: (context, index) {
                        final day = index - offset + 1;
                        if (day < 1 || day > days) {
                          return const SizedBox.shrink();
                        }
                        return Center(
                          child: CircleAvatar(
                            radius: 17,
                            backgroundColor: activeDays.contains(day)
                                ? AppColors.violet
                                : AppColors.surface,
                            child: Text(
                              '$day',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l.favoriteCards,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            deck.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Text(l.contentLoadError),
              data: (data) => favorites.isEmpty
                  ? Text(
                      l.noFavorites,
                      style: const TextStyle(color: AppColors.muted),
                    )
                  : Wrap(
                      spacing: 8,
                      children: favorites
                          .map(
                            (id) => Chip(
                              avatar: const Icon(
                                Icons.favorite,
                                size: 18,
                                color: AppColors.gold,
                              ),
                              label: Text(data.cards[id].name),
                            ),
                          )
                          .toList(),
                    ),
            ),
            const SizedBox(height: 20),
            Text(
              l.savedReadings,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            if (entries.isEmpty)
              Text(
                l.emptyJournal,
                style: const TextStyle(color: AppColors.muted),
              ),
            for (final entry in entries)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            tooltip: l.delete,
                            onPressed: () => ref
                                .read(journalProvider.notifier)
                                .delete(entry.id),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      Text(
                        DateFormat.yMMMd(l.localeName)
                            .add_Hm()
                            .format(entry.createdAt),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.text,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                      ),
                      TextButton(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: Text(entry.title),
                            content: SingleChildScrollView(
                              child: Text(entry.text),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                child: Text(l.close),
                              ),
                            ],
                          ),
                        ),
                        child: Text(l.readMore),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
