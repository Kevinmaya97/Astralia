import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final numerologyContentProvider = FutureProvider.family<List<String>, String>((
  ref,
  locale,
) async {
  final json = jsonDecode(
    await rootBundle.loadString('assets/data/numerology/content.json'),
  ) as Map<String, dynamic>;
  return List<String>.from(
    (json[locale.split('_').first] ?? json['en']) as List,
  );
});

String meaningFor(List<String> meanings, int number) {
  const values = [1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 22, 33];
  final index = values.indexOf(number);
  return meanings[index < 0 ? 0 : index];
}
