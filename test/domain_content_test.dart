import 'dart:convert';

import 'package:astralia/core/utils/astral_math.dart';
import 'package:astralia/features/horoscope/data/horoscope_repository.dart';
import 'package:astralia/features/tarot/data/tarot_repository.dart';
import 'package:astralia/shared/models/zodiac_sign.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('tarot contains 78 unique cards in all six languages', () async {
    final source = jsonDecode(
      await rootBundle.loadString('assets/data/tarot/deck.json'),
    ) as Map<String, dynamic>;
    for (final language in ['es', 'en', 'pt', 'fr', 'de', 'it']) {
      final deck = TarotDeck(source[language] as Map<String, dynamic>);
      expect(deck.cards.length, 78);
      expect(deck.cards.map((card) => card.id).toSet().length, 78);
      expect(deck.cards.where((card) => card.isMajor).length, 22);
      expect(deck.cards.every((card) => card.name.isNotEmpty), isTrue);
      expect(
        deck.dailyCard(DateTime(2026, 12, 5)).id,
        deck.dailyCard(DateTime(2026, 12, 5, 23, 50)).id,
      );
    }
  });

  test(
    'horoscope content is complete and stays stable within a period',
    () async {
      final source = jsonDecode(
        await rootBundle.loadString('assets/data/horoscope/content.json'),
      ) as Map<String, dynamic>;
      final facets = jsonDecode(
        await rootBundle.loadString('assets/data/horoscope/facets.json'),
      ) as Map<String, dynamic>;
      for (final language in ['es', 'en', 'pt', 'fr', 'de', 'it']) {
        final content = HoroscopeContent(
          source[language] as Map<String, dynamic>,
          facets[language] as Map<String, dynamic>,
        );
        expect(content.signs.length, 12);
        expect(content.strengths.length, 12);
        for (final category in HoroscopeCategory.values) {
          final first = content.reading(
            ZodiacSign.virgo,
            category,
            DateTime(2026, 12, 5),
          );
          final later = content.reading(
            ZodiacSign.virgo,
            category,
            DateTime(2026, 12, 5, 23),
          );
          expect(first.text, later.text);
          expect(first.advice, later.advice);
          expect(first.facets, later.facets);
          expect(first.expanded, later.expanded);
          expect(first.facets.length, HoroscopeFacet.values.length);
          expect(first.facets.values.every((text) => text.length > 60), isTrue);
          expect(first.expanded.length, 3);
          expect(first.expanded.toSet().length, 3);
          expect(first.expanded.join(' ').length, greaterThan(400));
          expect(first.number, inInclusiveRange(1, 9));
        }
        const focusFacets = {
          HoroscopeCategory.love: HoroscopeFacet.relationships,
          HoroscopeCategory.work: HoroscopeFacet.work,
          HoroscopeCategory.money: HoroscopeFacet.resources,
          HoroscopeCategory.wellbeing: HoroscopeFacet.wellbeing,
        };
        for (final pair in focusFacets.entries) {
          final reading = content.reading(
            ZodiacSign.virgo,
            pair.key,
            DateTime(2026, 12, 5),
          );
          expect(
            content.facets[pair.value]!.any(reading.text.contains),
            isTrue,
          );
          expect(reading.text.contains(reading.facets[pair.value]!), isFalse);
        }
        final weekStart = content.reading(
          ZodiacSign.virgo,
          HoroscopeCategory.weekly,
          DateTime(2026, 12, 7),
        );
        final weekEnd = content.reading(
          ZodiacSign.virgo,
          HoroscopeCategory.weekly,
          DateTime(2026, 12, 13),
        );
        expect(weekStart.facets, weekEnd.facets);
        final monthStart = content.reading(
          ZodiacSign.virgo,
          HoroscopeCategory.monthly,
          DateTime(2026, 12, 1),
        );
        final monthEnd = content.reading(
          ZodiacSign.virgo,
          HoroscopeCategory.monthly,
          DateTime(2026, 12, 31),
        );
        expect(monthStart.facets, monthEnd.facets);
      }
    },
  );

  test('zodiac boundaries and symbolic calculations are consistent', () {
    expect(ZodiacSign.fromBirth(DateTime(2000, 1, 1)), ZodiacSign.capricorn);
    expect(ZodiacSign.fromBirth(DateTime(2000, 3, 20)), ZodiacSign.pisces);
    expect(ZodiacSign.fromBirth(DateTime(2000, 3, 21)), ZodiacSign.aries);
    expect(reduceNumber(29), 11);
    expect(reduceNumber(29, keepMaster: false), 2);
    final ab = CompatibilityScore.forSigns(ZodiacSign.aries, ZodiacSign.libra);
    final ba = CompatibilityScore.forSigns(ZodiacSign.libra, ZodiacSign.aries);
    expect(ab.overall, ba.overall);
    expect(ab.love, ba.love);
    final newMoon = MoonPhase.at(DateTime.utc(2000, 1, 6, 18, 14));
    expect(newMoon.illumination, closeTo(0, 0.001));
    expect(newMoon.phaseIndex, 0);
    final symbols = symbolicNumbersForDay(
      ZodiacSign.aries,
      DateTime(2026, 12, 6),
    );
    expect(symbols.length, 3);
    expect(symbols.toSet().length, 3);
    expect(symbols.every((number) => number >= 1 && number <= 9), isTrue);
    expect(
      symbolicNumbersForDay(ZodiacSign.aries, DateTime(2026, 12, 6, 23)),
      symbols,
    );
  });
}
