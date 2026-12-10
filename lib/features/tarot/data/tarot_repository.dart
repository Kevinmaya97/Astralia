import 'dart:convert';

import 'package:astralia/core/utils/astral_math.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TarotCardData {
  const TarotCardData({
    required this.id,
    required this.name,
    required this.theme,
    required this.category,
    required this.keywords,
  });
  final int id;
  final String name;
  final String theme;
  final String category;
  final List<String> keywords;
  bool get isMajor => id < 22;
}

class TarotDeck {
  TarotDeck(Map<String, dynamic> data) {
    final majorNames = List<String>.from(data['majorNames'] as List);
    final majorThemes = List<String>.from(data['majorThemes'] as List);
    final suits = List<String>.from(data['suits'] as List);
    final suitThemes = List<String>.from(data['suitThemes'] as List);
    final ranks = List<String>.from(data['ranks'] as List);
    final rankThemes = List<String>.from(data['rankThemes'] as List);
    cards = [
      for (var i = 0; i < 22; i++)
        TarotCardData(
          id: i,
          name: majorNames[i],
          theme: majorThemes[i],
          category: 'major',
          keywords: [majorThemes[i]],
        ),
      for (var suit = 0; suit < 4; suit++)
        for (var rank = 0; rank < 14; rank++)
          TarotCardData(
            id: 22 + suit * 14 + rank,
            name: '${ranks[rank]} ${suits[suit]}',
            theme: '${rankThemes[rank]} · ${suitThemes[suit]}',
            category: suits[suit],
            keywords: [rankThemes[rank], suitThemes[suit]],
          ),
    ];
  }

  late final List<TarotCardData> cards;

  TarotCardData dailyCard(DateTime date) =>
      cards[stableIndex('${dayKey(date)}:daily-card', cards.length)];
}

final tarotDeckProvider = FutureProvider.family<TarotDeck, String>((
  ref,
  locale,
) async {
  final json = jsonDecode(
    await rootBundle.loadString('assets/data/tarot/deck.json'),
  ) as Map<String, dynamic>;
  return TarotDeck(
    (json[locale.split('_').first] ?? json['en']) as Map<String, dynamic>,
  );
});
