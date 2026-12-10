import 'package:astralia/shared/providers/preferences_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale?> {
  static const _key = 'preferred_locale';
  static const supported = {'es', 'en', 'pt', 'fr', 'de', 'it'};

  @override
  Locale? build() {
    final code = ref.read(preferencesProvider).getString(_key);
    return code != null && supported.contains(code) ? Locale(code) : null;
  }

  Future<void> select(String? code) async {
    if (code != null && !supported.contains(code)) return;
    state = code == null ? null : Locale(code);
    final preferences = ref.read(preferencesProvider);
    if (code == null) {
      await preferences.remove(_key);
    } else {
      await preferences.setString(_key, code);
    }
  }
}
