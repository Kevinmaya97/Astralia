import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/features/settings/data/notification_service.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:astralia/shared/providers/preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});
  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  late ReminderSettings _settings;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _settings = ReminderSettings.fromPreferences(ref.read(preferencesProvider));
  }

  Future<void> _save(ReminderSettings next, AppLocalizations l) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final saved = await NotificationService.instance.configure(
        next,
        l,
        ref.read(preferencesProvider),
      );
      if (saved) {
        setState(() => _settings = next);
      } else if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.notificationPermissionDenied)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.notificationScheduleError)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.notifications)),
      body: SectionFrame(
        title: l.notifications,
        subtitle: l.notificationsIntro,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchListTile(
              title: Text(l.dailyHoroscope),
              value: _settings.horoscope,
              onChanged: _busy
                  ? null
                  : (value) => _save(_settings.copyWith(horoscope: value), l),
            ),
            SwitchListTile(
              title: Text(l.cardOfTheDay),
              value: _settings.tarot,
              onChanged: _busy
                  ? null
                  : (value) => _save(_settings.copyWith(tarot: value), l),
            ),
            SwitchListTile(
              title: Text(l.moonCalendar),
              value: _settings.moon,
              onChanged: _busy
                  ? null
                  : (value) => _save(_settings.copyWith(moon: value), l),
            ),
            SwitchListTile(
              title: Text(l.newReflection),
              value: _settings.reflection,
              onChanged: _busy
                  ? null
                  : (value) => _save(_settings.copyWith(reflection: value), l),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              icon: const Icon(Icons.access_time),
              label: Text(
                '${l.reminderTime}: ${TimeOfDay(hour: _settings.hour, minute: _settings.minute).format(context)}',
              ),
              onPressed: _busy
                  ? null
                  : () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: _settings.hour,
                          minute: _settings.minute,
                        ),
                      );
                      if (time != null) {
                        await _save(
                          _settings.copyWith(
                            hour: time.hour,
                            minute: time.minute,
                          ),
                          l,
                        );
                      }
                    },
            ),
            const SizedBox(height: 12),
            Text(
              l.reminderSpacing,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            TextButton.icon(
              onPressed: _busy
                  ? null
                  : () => _save(const ReminderSettings(), l),
              icon: const Icon(Icons.notifications_off_outlined),
              label: Text(l.disableAllNotifications),
            ),
          ],
        ),
      ),
    );
  }
}
