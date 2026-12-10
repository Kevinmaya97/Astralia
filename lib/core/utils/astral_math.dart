import 'dart:math' as math;

import 'package:astralia/shared/models/zodiac_sign.dart';

int stableIndex(String key, int length) {
  var hash = 2166136261;
  for (final unit in key.codeUnits) {
    hash = ((hash ^ unit) * 16777619) & 0xffffffff;
  }
  return hash % length;
}

String dayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// Three distinct numerology symbols for reflection, stable for a local day.
List<int> symbolicNumbersForDay(ZodiacSign sign, DateTime date) {
  final numbers = List<int>.generate(9, (index) => index + 1);
  final seed = '${dayKey(date)}:${sign.index}:symbolic-numbers';
  for (var index = numbers.length - 1; index > 0; index--) {
    final swapWith = stableIndex('$seed:$index', index + 1);
    final previous = numbers[index];
    numbers[index] = numbers[swapWith];
    numbers[swapWith] = previous;
  }
  return numbers.take(3).toList();
}

int digitSum(int value) {
  var sum = 0;
  for (final digit in value.abs().toString().split('')) {
    sum += int.parse(digit);
  }
  return sum;
}

int reduceNumber(int value, {bool keepMaster = true}) {
  var result = value;
  while (result > 9 && !(keepMaster && const {11, 22, 33}.contains(result))) {
    result = digitSum(result);
  }
  return result;
}

int lifePathNumber(DateTime birth) => reduceNumber(
  digitSum(birth.day) + digitSum(birth.month) + digitSum(birth.year),
);

int personalYearNumber(DateTime birth, DateTime date) => reduceNumber(
  digitSum(birth.day) + digitSum(birth.month) + digitSum(date.year),
);

int personalDayNumber(DateTime birth, DateTime date) => reduceNumber(
  personalYearNumber(birth, date) + digitSum(date.month) + digitSum(date.day),
);

class MoonPhase {
  const MoonPhase(
    this.fraction,
    this.illumination,
    this.phaseIndex,
    this.nextNew,
    this.nextFull,
  );

  final double fraction;
  final double illumination;
  final int phaseIndex;
  final DateTime nextNew;
  final DateTime nextFull;

  static const synodicDays = 29.530588853;
  static final _epoch = DateTime.utc(2000, 1, 6, 18, 14);

  /// Mean synodic approximation. Phase boundaries may differ by several hours
  /// from an ephemeris; the UI labels all values approximate.
  factory MoonPhase.at(DateTime date) {
    final utc = date.toUtc();
    final cycles =
        utc.difference(_epoch).inMilliseconds / 86400000 / synodicDays;
    final fraction = cycles - cycles.floor();
    final illumination = (1 - math.cos(2 * math.pi * fraction)) / 2;
    final nextNewDays = (1 - fraction) * synodicDays;
    final nextFullDays =
        (fraction < .5 ? .5 - fraction : 1.5 - fraction) * synodicDays;
    return MoonPhase(
      fraction,
      illumination,
      ((fraction * 8) + .5).floor() % 8,
      utc
          .add(Duration(milliseconds: (nextNewDays * 86400000).round()))
          .toLocal(),
      utc
          .add(Duration(milliseconds: (nextFullDays * 86400000).round()))
          .toLocal(),
    );
  }
}

class CompatibilityScore {
  const CompatibilityScore(
    this.overall,
    this.love,
    this.friendship,
    this.communication,
    this.work,
  );
  final int overall;
  final int love;
  final int friendship;
  final int communication;
  final int work;

  factory CompatibilityScore.forSigns(ZodiacSign a, ZodiacSign b) {
    final same = a.element == b.element;
    final complementary =
        const {
          'fire': 'air',
          'air': 'fire',
          'earth': 'water',
          'water': 'earth',
        }[a.element] ==
        b.element;
    final base = same
        ? 76
        : complementary
        ? 71
        : 56;
    final pair = [a.index, b.index]..sort();
    final variation = stableIndex('${pair.first}:${pair.last}', 17) - 8;
    int score(int offset) => (base + variation + offset).clamp(35, 92);
    return CompatibilityScore(
      score(0),
      score(4),
      score(-1),
      score(-4),
      score(2),
    );
  }
}
