import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/features/journal/data/journal_repository.dart';
import 'package:astralia/features/ads/data/ad_service.dart';
import 'package:astralia/features/settings/data/notification_service.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:astralia/shared/providers/locale_provider.dart';
import 'package:astralia/shared/providers/profile_provider.dart';
import 'package:astralia/shared/providers/preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _deleteAll(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.deleteAllData),
        content: Text(l.deleteAllConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await NotificationService.instance.disableAll(
      ref.read(preferencesProvider),
    );
    await ref.read(journalProvider.notifier).clearAll();
    await ref.read(profileProvider.notifier).clear();
    await ref.read(localeProvider.notifier).select(null);
    final preferences = ref.read(preferencesProvider);
    for (final key in [
      'ad_day',
      'ad_interstitial_count',
      'ad_last_interstitial',
    ]) {
      await preferences.remove(key);
    }
    if (context.mounted) context.go('/onboarding');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final code = ref.watch(localeProvider)?.languageCode;
    return SectionFrame(
      title: profile.name.isEmpty ? l.profile : profile.name,
      subtitle: profile.sign == null
          ? l.profileIntro
          : '${profile.sign!.symbol} ${profile.sign!.name(l.localeName)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CosmicTile(
            icon: Icons.manage_accounts_outlined,
            title: l.editProfile,
            subtitle: l.editProfileDetail,
            onTap: () => context.push('/profile/edit'),
          ),
          CosmicTile(
            icon: Icons.menu_book_outlined,
            title: l.journal,
            subtitle: l.journalIntro,
            onTap: () => context.push('/journal'),
          ),
          CosmicTile(
            icon: Icons.notifications_outlined,
            title: l.notifications,
            subtitle: l.notificationsDetail,
            onTap: () => context.push('/profile/notifications'),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.language,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    key: ValueKey(code),
                    initialValue: code ?? 'system',
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.language),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'system',
                        child: Text(l.systemLanguage),
                      ),
                      const DropdownMenuItem(
                        value: 'es',
                        child: Text('Español'),
                      ),
                      const DropdownMenuItem(
                        value: 'en',
                        child: Text('English'),
                      ),
                      const DropdownMenuItem(
                        value: 'pt',
                        child: Text('Português'),
                      ),
                      const DropdownMenuItem(
                        value: 'fr',
                        child: Text('Français'),
                      ),
                      const DropdownMenuItem(
                        value: 'de',
                        child: Text('Deutsch'),
                      ),
                      const DropdownMenuItem(
                        value: 'it',
                        child: Text('Italiano'),
                      ),
                    ],
                    onChanged: (value) => ref
                        .read(localeProvider.notifier)
                        .select(value == 'system' ? null : value),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          CosmicTile(
            icon: Icons.privacy_tip_outlined,
            title: l.privacyPolicy,
            subtitle: l.privacyDetailShort,
            onTap: () => context.push('/profile/privacy'),
          ),
          CosmicTile(
            icon: Icons.description_outlined,
            title: l.terms,
            subtitle: l.termsDetail,
            onTap: () => context.push('/profile/terms'),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: AdService.instance.privacyOptionsRequired,
            builder: (context, required, child) => required
                ? CosmicTile(
                    icon: Icons.ads_click_outlined,
                    title: l.adPrivacyChoices,
                    subtitle: l.adPrivacyChoicesDetail,
                    onTap: () async {
                      final shown = await AdService.instance
                          .showPrivacyOptions();
                      if (!shown && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l.adPrivacyUnavailable)),
                        );
                      }
                    },
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _deleteAll(context, ref, l),
            icon: const Icon(Icons.delete_forever_outlined),
            label: Text(l.deleteAllData),
          ),
          const SizedBox(height: 22),
          Text(
            l.entertainmentNotice,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          const Text(
            'Nova Force Developers',
            style: TextStyle(color: AppColors.goldLight),
          ),
        ],
      ),
    );
  }
}
