import 'package:astralia/shared/models/zodiac_sign.dart';
import 'package:astralia/shared/providers/preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocalProfile {
  const LocalProfile({
    this.name = '',
    this.birthDate,
    this.birthHour,
    this.birthMinute,
    this.preferredSign,
    this.onboarded = false,
  });
  final String name;
  final DateTime? birthDate;
  final int? birthHour;
  final int? birthMinute;
  final ZodiacSign? preferredSign;
  final bool onboarded;

  ZodiacSign? get sign =>
      preferredSign ??
      (birthDate == null ? null : ZodiacSign.fromBirth(birthDate!));

  LocalProfile copyWith({
    String? name,
    DateTime? birthDate,
    int? birthHour,
    int? birthMinute,
    ZodiacSign? preferredSign,
    bool? onboarded,
  }) => LocalProfile(
    name: name ?? this.name,
    birthDate: birthDate ?? this.birthDate,
    birthHour: birthHour ?? this.birthHour,
    birthMinute: birthMinute ?? this.birthMinute,
    preferredSign: preferredSign ?? this.preferredSign,
    onboarded: onboarded ?? this.onboarded,
  );
}

final profileProvider = NotifierProvider<ProfileController, LocalProfile>(
  ProfileController.new,
);

class ProfileController extends Notifier<LocalProfile> {
  @override
  LocalProfile build() {
    final prefs = ref.read(preferencesProvider);
    final birth = DateTime.tryParse(prefs.getString('birth_date') ?? '');
    final index = prefs.getInt('preferred_sign');
    return LocalProfile(
      name: prefs.getString('name') ?? '',
      birthDate: birth,
      birthHour: prefs.getInt('birth_hour'),
      birthMinute: prefs.getInt('birth_minute'),
      preferredSign: index == null || index < 0 || index >= 12
          ? null
          : ZodiacSign.values[index],
      onboarded: prefs.getBool('onboarded') ?? false,
    );
  }

  Future<void> save(LocalProfile value) async {
    final prefs = ref.read(preferencesProvider);
    await prefs.setString('name', value.name.trim());
    if (value.birthDate != null) {
      await prefs.setString('birth_date', value.birthDate!.toIso8601String());
    } else {
      await prefs.remove('birth_date');
    }
    if (value.birthHour != null) {
      await prefs.setInt('birth_hour', value.birthHour!);
    } else {
      await prefs.remove('birth_hour');
    }
    if (value.birthMinute != null) {
      await prefs.setInt('birth_minute', value.birthMinute!);
    } else {
      await prefs.remove('birth_minute');
    }
    if (value.preferredSign != null) {
      await prefs.setInt('preferred_sign', value.preferredSign!.index);
    } else {
      await prefs.remove('preferred_sign');
    }
    await prefs.setBool('onboarded', value.onboarded);
    state = value;
  }

  Future<void> clear() async {
    final prefs = ref.read(preferencesProvider);
    for (final key in [
      'name',
      'birth_date',
      'birth_hour',
      'birth_minute',
      'preferred_sign',
      'onboarded',
    ]) {
      await prefs.remove(key);
    }
    state = const LocalProfile();
  }
}
