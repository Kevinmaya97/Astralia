import 'dart:io';

import 'package:astralia/l10n/app_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class ReminderSettings {
  const ReminderSettings({
    this.horoscope = false,
    this.tarot = false,
    this.moon = false,
    this.reflection = false,
    this.hour = 9,
    this.minute = 0,
  });
  final bool horoscope;
  final bool tarot;
  final bool moon;
  final bool reflection;
  final int hour;
  final int minute;

  bool get anyEnabled => horoscope || tarot || moon || reflection;

  factory ReminderSettings.fromPreferences(SharedPreferences prefs) =>
      ReminderSettings(
        horoscope: prefs.getBool('reminder_horoscope') ?? false,
        tarot: prefs.getBool('reminder_tarot') ?? false,
        moon: prefs.getBool('reminder_moon') ?? false,
        reflection: prefs.getBool('reminder_reflection') ?? false,
        hour: prefs.getInt('reminder_hour') ?? 9,
        minute: prefs.getInt('reminder_minute') ?? 0,
      );

  ReminderSettings copyWith({
    bool? horoscope,
    bool? tarot,
    bool? moon,
    bool? reflection,
    int? hour,
    int? minute,
  }) => ReminderSettings(
    horoscope: horoscope ?? this.horoscope,
    tarot: tarot ?? this.tarot,
    moon: moon ?? this.moon,
    reflection: reflection ?? this.reflection,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
  );

  Future<void> persist(SharedPreferences prefs) async {
    await prefs.setBool('reminder_horoscope', horoscope);
    await prefs.setBool('reminder_tarot', tarot);
    await prefs.setBool('reminder_moon', moon);
    await prefs.setBool('reminder_reflection', reflection);
    await prefs.setInt('reminder_hour', hour);
    await prefs.setInt('reminder_minute', minute);
  }

  Future<void> clear(SharedPreferences prefs) async {
    for (final key in [
      'reminder_horoscope',
      'reminder_tarot',
      'reminder_moon',
      'reminder_reflection',
      'reminder_hour',
      'reminder_minute',
    ]) {
      await prefs.remove(key);
    }
  }
}

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> initialize() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezone.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  Future<bool> configure(
    ReminderSettings settings,
    AppLocalizations l,
    SharedPreferences prefs,
  ) async {
    await initialize();
    if (settings.anyEnabled) {
      bool granted = true;
      if (Platform.isAndroid) {
        granted =
            await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false;
      } else if (Platform.isIOS) {
        granted =
            await _plugin
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, badge: true, sound: true) ??
            false;
      }
      if (!granted) return false;
    }
    for (var id = 101; id <= 104; id++) {
      await _plugin.cancel(id: id);
    }
    final enabled = [
      settings.horoscope,
      settings.tarot,
      settings.moon,
      settings.reflection,
    ];
    final titles = [
      l.reminderHoroscopeTitle,
      l.reminderTarotTitle,
      l.reminderMoonTitle,
      l.reminderReflectionTitle,
    ];
    final bodies = [
      l.reminderHoroscopeBody,
      l.reminderTarotBody,
      l.reminderMoonBody,
      l.reminderReflectionBody,
    ];
    final now = tz.TZDateTime.now(tz.local);
    for (var i = 0; i < 4; i++) {
      if (!enabled[i]) continue;
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        settings.hour,
        settings.minute + i * 15,
      );
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        id: 101 + i,
        title: titles[i],
        body: bodies[i],
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'astralia_reflections',
            'Astralia',
            channelDescription: 'Optional daily reflections',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
    await settings.persist(prefs);
    return true;
  }

  Future<void> disableAll(SharedPreferences prefs) async {
    await initialize();
    for (var id = 101; id <= 104; id++) {
      await _plugin.cancel(id: id);
    }
    await const ReminderSettings().clear(prefs);
  }
}
