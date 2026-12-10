enum ZodiacSign {
  aries('♈', 'fire', 'Mars', 3, 21),
  taurus('♉', 'earth', 'Venus', 4, 20),
  gemini('♊', 'air', 'Mercury', 5, 21),
  cancer('♋', 'water', 'Moon', 6, 21),
  leo('♌', 'fire', 'Sun', 7, 23),
  virgo('♍', 'earth', 'Mercury', 8, 23),
  libra('♎', 'air', 'Venus', 9, 23),
  scorpio('♏', 'water', 'Mars', 10, 23),
  sagittarius('♐', 'fire', 'Jupiter', 11, 22),
  capricorn('♑', 'earth', 'Saturn', 12, 22),
  aquarius('♒', 'air', 'Saturn', 1, 20),
  pisces('♓', 'water', 'Jupiter', 2, 19);

  const ZodiacSign(
    this.symbol,
    this.element,
    this.ruler,
    this.startMonth,
    this.startDay,
  );

  final String symbol;
  final String element;
  final String ruler;
  final int startMonth;
  final int startDay;

  static const _names = <String, List<String>>{
    'es': [
      'Aries',
      'Tauro',
      'Géminis',
      'Cáncer',
      'Leo',
      'Virgo',
      'Libra',
      'Escorpio',
      'Sagitario',
      'Capricornio',
      'Acuario',
      'Piscis',
    ],
    'en': [
      'Aries',
      'Taurus',
      'Gemini',
      'Cancer',
      'Leo',
      'Virgo',
      'Libra',
      'Scorpio',
      'Sagittarius',
      'Capricorn',
      'Aquarius',
      'Pisces',
    ],
    'pt': [
      'Áries',
      'Touro',
      'Gêmeos',
      'Câncer',
      'Leão',
      'Virgem',
      'Libra',
      'Escorpião',
      'Sagitário',
      'Capricórnio',
      'Aquário',
      'Peixes',
    ],
    'fr': [
      'Bélier',
      'Taureau',
      'Gémeaux',
      'Cancer',
      'Lion',
      'Vierge',
      'Balance',
      'Scorpion',
      'Sagittaire',
      'Capricorne',
      'Verseau',
      'Poissons',
    ],
    'de': [
      'Widder',
      'Stier',
      'Zwillinge',
      'Krebs',
      'Löwe',
      'Jungfrau',
      'Waage',
      'Skorpion',
      'Schütze',
      'Steinbock',
      'Wassermann',
      'Fische',
    ],
    'it': [
      'Ariete',
      'Toro',
      'Gemelli',
      'Cancro',
      'Leone',
      'Vergine',
      'Bilancia',
      'Scorpione',
      'Sagittario',
      'Capricorno',
      'Acquario',
      'Pesci',
    ],
  };

  String name(String locale) => (_names[locale] ?? _names['en']!)[index];

  static ZodiacSign fromBirth(DateTime date) {
    final calendarOrder = [...ZodiacSign.values]
      ..sort((a, b) {
        final month = a.startMonth.compareTo(b.startMonth);
        return month != 0 ? month : a.startDay.compareTo(b.startDay);
      });
    for (final sign in calendarOrder.reversed) {
      if (date.month > sign.startMonth ||
          date.month == sign.startMonth && date.day >= sign.startDay) {
        return sign;
      }
    }
    return ZodiacSign.capricorn;
  }

  static ZodiacSign fromName(String? name) => ZodiacSign.values.firstWhere(
    (sign) =>
        sign.name('es').toLowerCase() == name?.toLowerCase() ||
        sign.name('en').toLowerCase() == name?.toLowerCase(),
    orElse: () => ZodiacSign.aries,
  );
}
