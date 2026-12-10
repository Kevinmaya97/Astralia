import 'dart:convert';
import 'dart:io';

import 'package:astralia/app/astralia_app.dart';
import 'package:astralia/features/horoscope/data/horoscope_repository.dart';
import 'package:astralia/features/numerology/data/numerology_repository.dart';
import 'package:astralia/shared/providers/locale_provider.dart';
import 'package:astralia/shared/providers/preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the five main destinations are reachable', (tester) async {
    SharedPreferences.setMockInitialValues({
      'preferred_locale': 'es',
      'onboarded': true,
    });
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [preferencesProvider.overrideWithValue(preferences)],
        child: const AstraliaApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('Bienvenido a Astralia'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.stars_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    expect(find.text('Horóscopo diario'), findsWidgets);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.style_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
    expect(find.text('Carta del día'), findsWidgets);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.nights_stay_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
    expect(find.text('Calendario lunar'), findsWidgets);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.person_outline),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      4,
    );
    expect(find.text('Idioma'), findsWidgets);
  });

  test('language preference is restored and saved locally', () async {
    SharedPreferences.setMockInitialValues({'preferred_locale': 'fr'});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    expect(container.read(localeProvider)?.languageCode, 'fr');
    await container.read(localeProvider.notifier).select('pt');
    expect(preferences.getString('preferred_locale'), 'pt');
    await container.read(localeProvider.notifier).select(null);
    expect(preferences.getString('preferred_locale'), isNull);
  });

  testWidgets('horoscope shows five areas and unlocks its extra reading', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'preferred_locale': 'es',
      'onboarded': true,
    });
    final preferences = await SharedPreferences.getInstance();
    final horoscopeSource = jsonDecode(
      File('assets/data/horoscope/content.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final facetSource = jsonDecode(
      File('assets/data/horoscope/facets.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final numerologySource = jsonDecode(
      File('assets/data/numerology/content.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final content = HoroscopeContent(
      horoscopeSource['es'] as Map<String, dynamic>,
      facetSource['es'] as Map<String, dynamic>,
    );
    final meanings = List<String>.from(numerologySource['es'] as List);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          horoscopeContentProvider('es').overrideWith((ref) async => content),
          numerologyContentProvider('es').overrideWith((ref) async => meanings),
        ],
        child: const AstraliaApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.stars_outlined),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Tu lectura en cinco facetas'), findsOneWidget);
    expect(find.text('Vínculos'), findsOneWidget);
    expect(find.text('Trabajo'), findsWidgets);
    expect(find.text('Crecimiento personal'), findsOneWidget);

    final unlock = find.text('Ampliar lectura y descubrir números simbólicos');
    await tester.dragUntilVisible(
      unlock,
      find.ancestor(of: unlock, matching: find.byType(ListView)).first,
      const Offset(0, -350),
    );
    await tester.pump();
    await tester.tap(unlock);
    await tester.pumpAndSettle();
    expect(find.text('Lectura ampliada'), findsOneWidget);
    expect(find.text('Tus números simbólicos de hoy'), findsOneWidget);
    expect(
      find.textContaining('No tienen capacidad predictiva'),
      findsOneWidget,
    );
  });
}
