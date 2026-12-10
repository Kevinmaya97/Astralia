import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.createdAt,
    required this.type,
    required this.title,
    required this.text,
    this.cardIds = const [],
  });
  final String id;
  final DateTime createdAt;
  final String type;
  final String title;
  final String text;
  final List<int> cardIds;

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'type': type,
    'title': title,
    'text': text,
    'cardIds': cardIds,
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    id: json['id'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    type: json['type'] as String,
    title: json['title'] as String,
    text: json['text'] as String,
    cardIds: List<int>.from(json['cardIds'] as List? ?? []),
  );
}

final journalProvider = NotifierProvider<JournalController, List<JournalEntry>>(
  JournalController.new,
);

class JournalController extends Notifier<List<JournalEntry>> {
  Box<String> get _box => Hive.box<String>('journal');
  Box<bool> get _favorites => Hive.box<bool>('favorites');

  @override
  List<JournalEntry> build() {
    final entries = <JournalEntry>[];
    for (final value in _box.values) {
      try {
        entries.add(
          JournalEntry.fromJson(jsonDecode(value) as Map<String, dynamic>),
        );
      } catch (_) {
        // Keep other entries readable if one local record is damaged.
      }
    }
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  Future<void> add({
    required String type,
    required String title,
    required String text,
    List<int> cardIds = const [],
  }) async {
    final now = DateTime.now();
    final entry = JournalEntry(
      id: now.microsecondsSinceEpoch.toString(),
      createdAt: now,
      type: type,
      title: title,
      text: text,
      cardIds: cardIds,
    );
    await _box.put(entry.id, jsonEncode(entry.toJson()));
    state = [entry, ...state];
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
    state = state.where((entry) => entry.id != id).toList();
  }

  bool isFavorite(int cardId) => _favorites.get(cardId) ?? false;

  Future<void> toggleFavorite(int cardId) async {
    await _favorites.put(cardId, !isFavorite(cardId));
    state = [...state];
  }

  List<int> get favoriteCardIds =>
      _favorites.keys.cast<int>().where(isFavorite).toList();

  Future<void> clearAll() async {
    await _box.clear();
    await _favorites.clear();
    state = [];
  }

  String exportJson() => jsonEncode({
    'format': 'astralia-journal-v1',
    'entries': state.map((entry) => entry.toJson()).toList(),
    'favoriteCardIds': favoriteCardIds,
  });
}
