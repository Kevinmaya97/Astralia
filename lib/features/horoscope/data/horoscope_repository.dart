import 'dart:convert';

import 'package:astralia/core/utils/astral_math.dart';
import 'package:astralia/shared/models/zodiac_sign.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HoroscopeCategory { daily, weekly, monthly, love, work, money, wellbeing }

enum HoroscopeFacet { relationships, work, resources, wellbeing, growth }

class HoroscopeContent {
  HoroscopeContent(Map<String, dynamic> data, Map<String, dynamic> facetData)
    : signs = List<String>.from(data['signs'] as List),
      strengths = List<String>.from(data['strengths'] as List),
      prompts = List<String>.from(data['prompts'] as List),
      advice = List<String>.from(data['advice'] as List),
      colors = List<String>.from(data['colors'] as List),
      facets = {
        for (final facet in HoroscopeFacet.values)
          facet: List<String>.from(facetData[facet.name] as List),
      },
      expanded = List<String>.from(facetData['expanded'] as List);

  final List<String> signs;
  final List<String> strengths;
  final List<String> prompts;
  final List<String> advice;
  final List<String> colors;
  final Map<HoroscopeFacet, List<String>> facets;
  final List<String> expanded;

  HoroscopeReading reading(
    ZodiacSign sign,
    HoroscopeCategory category,
    DateTime date,
  ) {
    final period = switch (category) {
      HoroscopeCategory.weekly => dayKey(
        date.subtract(Duration(days: date.weekday - 1)),
      ),
      HoroscopeCategory.monthly => '${date.year}-${date.month}',
      _ => dayKey(date),
    };
    final seed = '$period:${sign.index}:${category.name}';
    final firstPrompt = stableIndex('$seed:prompt', prompts.length);
    final secondPrompt =
        (firstPrompt +
            1 +
            stableIndex('$seed:second-prompt', prompts.length - 1)) %
        prompts.length;
    final expandedStart = stableIndex('$seed:expanded', expanded.length);
    final facetIndexes = {
      for (final facet in HoroscopeFacet.values)
        facet: stableIndex('$seed:${facet.name}', facets[facet]!.length),
    };
    final focusFacet = switch (category) {
      HoroscopeCategory.love => HoroscopeFacet.relationships,
      HoroscopeCategory.work => HoroscopeFacet.work,
      HoroscopeCategory.money => HoroscopeFacet.resources,
      HoroscopeCategory.wellbeing => HoroscopeFacet.wellbeing,
      _ => null,
    };
    final focusedText = focusFacet == null
        ? null
        : facets[focusFacet]![(facetIndexes[focusFacet]! +
                  1 +
                  stableIndex('$seed:focus', facets[focusFacet]!.length - 1)) %
              facets[focusFacet]!.length];
    return HoroscopeReading(
      text: focusedText == null
          ? '${prompts[firstPrompt]} ${prompts[secondPrompt]}'
          : '$focusedText\n\n${prompts[firstPrompt]}',
      advice: advice[stableIndex('$seed:advice', advice.length)],
      color: colors[stableIndex('$seed:color', colors.length)],
      number: stableIndex('$seed:number', 9) + 1,
      facets: {
        for (final facet in HoroscopeFacet.values)
          facet: facets[facet]![facetIndexes[facet]!],
      },
      expanded: [
        for (var i = 0; i < 3; i++)
          expanded[(expandedStart + i * 2) % expanded.length],
      ],
    );
  }
}

class HoroscopeReading {
  const HoroscopeReading({
    required this.text,
    required this.advice,
    required this.color,
    required this.number,
    required this.facets,
    required this.expanded,
  });
  final String text;
  final String advice;
  final String color;
  final int number;
  final Map<HoroscopeFacet, String> facets;
  final List<String> expanded;
}

final horoscopeContentProvider =
    FutureProvider.family<HoroscopeContent, String>((ref, locale) async {
      final source = await Future.wait([
        rootBundle.loadString('assets/data/horoscope/content.json'),
        rootBundle.loadString('assets/data/horoscope/facets.json'),
      ]);
      final json = jsonDecode(source[0]) as Map<String, dynamic>;
      final facets = jsonDecode(source[1]) as Map<String, dynamic>;
      final language = locale.split('_').first;
      return HoroscopeContent(
        (json[language] ?? json['en']) as Map<String, dynamic>,
        (facets[language] ?? facets['en']) as Map<String, dynamic>,
      );
    });
