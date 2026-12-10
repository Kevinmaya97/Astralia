import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt'),
  ];

  /// No description provided for @home.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get home;

  /// No description provided for @horoscope.
  ///
  /// In es, this message translates to:
  /// **'Horóscopo'**
  String get horoscope;

  /// No description provided for @tarot.
  ///
  /// In es, this message translates to:
  /// **'Tarot'**
  String get tarot;

  /// No description provided for @universe.
  ///
  /// In es, this message translates to:
  /// **'Universo'**
  String get universe;

  /// No description provided for @profile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profile;

  /// No description provided for @welcome.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a Astralia'**
  String get welcome;

  /// No description provided for @slogan.
  ///
  /// In es, this message translates to:
  /// **'Descubre lo que las estrellas tienen para ti'**
  String get slogan;

  /// No description provided for @discoverUniverse.
  ///
  /// In es, this message translates to:
  /// **'Un universo por descubrir'**
  String get discoverUniverse;

  /// No description provided for @intro.
  ///
  /// In es, this message translates to:
  /// **'Un espacio para explorar símbolos, historias y momentos de reflexión.'**
  String get intro;

  /// No description provided for @explore.
  ///
  /// In es, this message translates to:
  /// **'Explora Astralia'**
  String get explore;

  /// No description provided for @horoscopeTeaser.
  ///
  /// In es, this message translates to:
  /// **'Conoce los doce signos del zodiaco'**
  String get horoscopeTeaser;

  /// No description provided for @tarotTeaser.
  ///
  /// In es, this message translates to:
  /// **'Descubre el lenguaje simbólico de las cartas'**
  String get tarotTeaser;

  /// No description provided for @universeTeaser.
  ///
  /// In es, this message translates to:
  /// **'Luna, números y conexiones'**
  String get universeTeaser;

  /// No description provided for @entertainmentNotice.
  ///
  /// In es, this message translates to:
  /// **'Contenido de entretenimiento y reflexión personal. No es una predicción ni una guía para decisiones importantes.'**
  String get entertainmentNotice;

  /// No description provided for @horoscopeIntro.
  ///
  /// In es, this message translates to:
  /// **'Conoce las tradiciones y símbolos de los doce signos del zodiaco.'**
  String get horoscopeIntro;

  /// No description provided for @dailyHoroscope.
  ///
  /// In es, this message translates to:
  /// **'Horóscopo diario'**
  String get dailyHoroscope;

  /// No description provided for @dailyHoroscopeDetail.
  ///
  /// In es, this message translates to:
  /// **'Una nueva perspectiva simbólica cada día'**
  String get dailyHoroscopeDetail;

  /// No description provided for @weeklyHoroscope.
  ///
  /// In es, this message translates to:
  /// **'Horóscopo semanal'**
  String get weeklyHoroscope;

  /// No description provided for @weeklyHoroscopeDetail.
  ///
  /// In es, this message translates to:
  /// **'Temas para reflexionar durante la semana'**
  String get weeklyHoroscopeDetail;

  /// No description provided for @monthlyHoroscope.
  ///
  /// In es, this message translates to:
  /// **'Horóscopo mensual'**
  String get monthlyHoroscope;

  /// No description provided for @monthlyHoroscopeDetail.
  ///
  /// In es, this message translates to:
  /// **'Una mirada más amplia al mes'**
  String get monthlyHoroscopeDetail;

  /// No description provided for @tarotIntro.
  ///
  /// In es, this message translates to:
  /// **'Explora las cartas como una herramienta de imaginación y reflexión.'**
  String get tarotIntro;

  /// No description provided for @cardOfTheDay.
  ///
  /// In es, this message translates to:
  /// **'Carta del día'**
  String get cardOfTheDay;

  /// No description provided for @cardOfTheDayDetail.
  ///
  /// In es, this message translates to:
  /// **'Un símbolo para tu jornada'**
  String get cardOfTheDayDetail;

  /// No description provided for @loveReading.
  ///
  /// In es, this message translates to:
  /// **'Tarot del amor'**
  String get loveReading;

  /// No description provided for @loveReadingDetail.
  ///
  /// In es, this message translates to:
  /// **'Preguntas para reflexionar sobre tus vínculos'**
  String get loveReadingDetail;

  /// No description provided for @threeCardReading.
  ///
  /// In es, this message translates to:
  /// **'Tirada de tres cartas'**
  String get threeCardReading;

  /// No description provided for @threeCardReadingDetail.
  ///
  /// In es, this message translates to:
  /// **'Tres perspectivas para una pregunta'**
  String get threeCardReadingDetail;

  /// No description provided for @universeIntro.
  ///
  /// In es, this message translates to:
  /// **'Explora otros lenguajes simbólicos y el cielo nocturno.'**
  String get universeIntro;

  /// No description provided for @moonCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario lunar'**
  String get moonCalendar;

  /// No description provided for @moonCalendarDetail.
  ///
  /// In es, this message translates to:
  /// **'Sigue las fases de la Luna'**
  String get moonCalendarDetail;

  /// No description provided for @numerology.
  ///
  /// In es, this message translates to:
  /// **'Numerología'**
  String get numerology;

  /// No description provided for @numerologyDetail.
  ///
  /// In es, this message translates to:
  /// **'Descubre interpretaciones tradicionales de los números'**
  String get numerologyDetail;

  /// No description provided for @compatibility.
  ///
  /// In es, this message translates to:
  /// **'Compatibilidad zodiacal'**
  String get compatibility;

  /// No description provided for @compatibilityDetail.
  ///
  /// In es, this message translates to:
  /// **'Compara rasgos simbólicos de dos signos'**
  String get compatibilityDetail;

  /// No description provided for @birthChart.
  ///
  /// In es, this message translates to:
  /// **'Carta astral'**
  String get birthChart;

  /// No description provided for @birthChartDetail.
  ///
  /// In es, this message translates to:
  /// **'Una rueda del cielo en el momento de nacer'**
  String get birthChartDetail;

  /// No description provided for @contentInPreparation.
  ///
  /// In es, this message translates to:
  /// **'Estamos preparando esta experiencia para una próxima fase.'**
  String get contentInPreparation;

  /// No description provided for @profileIntro.
  ///
  /// In es, this message translates to:
  /// **'Personaliza tu experiencia sin crear una cuenta.'**
  String get profileIntro;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma del dispositivo'**
  String get systemLanguage;

  /// No description provided for @privacyFirst.
  ///
  /// In es, this message translates to:
  /// **'Tu espacio, tus datos'**
  String get privacyFirst;

  /// No description provided for @privacyDetail.
  ///
  /// In es, this message translates to:
  /// **'La preferencia de idioma se guarda en este dispositivo. No necesitas registrarte para explorar Astralia.'**
  String get privacyDetail;

  /// No description provided for @onboardingTitle1.
  ///
  /// In es, this message translates to:
  /// **'Descubre tu universo'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In es, this message translates to:
  /// **'Un lugar sereno para explorar el cielo y reflexionar a tu ritmo.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In es, this message translates to:
  /// **'Tu horóscopo diario'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In es, this message translates to:
  /// **'Encuentra una nueva pregunta simbólica para cada día.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In es, this message translates to:
  /// **'El lenguaje del tarot'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In es, this message translates to:
  /// **'Descubre las 78 cartas y crea lecturas para reflexionar.'**
  String get onboardingBody3;

  /// No description provided for @onboardingTitle4.
  ///
  /// In es, this message translates to:
  /// **'Hazlo tuyo'**
  String get onboardingTitle4;

  /// No description provided for @onboardingBody4.
  ///
  /// In es, this message translates to:
  /// **'Estos datos son opcionales y permanecen en tu dispositivo.'**
  String get onboardingBody4;

  /// No description provided for @skip.
  ///
  /// In es, this message translates to:
  /// **'Omitir'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// No description provided for @begin.
  ///
  /// In es, this message translates to:
  /// **'Comenzar'**
  String get begin;

  /// No description provided for @optionalName.
  ///
  /// In es, this message translates to:
  /// **'Nombre o apodo (opcional)'**
  String get optionalName;

  /// No description provided for @optionalBirthDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento (opcional)'**
  String get optionalBirthDate;

  /// No description provided for @optionalBirthTime.
  ///
  /// In es, this message translates to:
  /// **'Hora de nacimiento (opcional)'**
  String get optionalBirthTime;

  /// No description provided for @zodiacSign.
  ///
  /// In es, this message translates to:
  /// **'Signo zodiacal'**
  String get zodiacSign;

  /// No description provided for @automatic.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get automatic;

  /// No description provided for @loveHoroscope.
  ///
  /// In es, this message translates to:
  /// **'Amor'**
  String get loveHoroscope;

  /// No description provided for @workHoroscope.
  ///
  /// In es, this message translates to:
  /// **'Trabajo'**
  String get workHoroscope;

  /// No description provided for @moneyHoroscope.
  ///
  /// In es, this message translates to:
  /// **'Dinero'**
  String get moneyHoroscope;

  /// No description provided for @wellbeing.
  ///
  /// In es, this message translates to:
  /// **'Bienestar'**
  String get wellbeing;

  /// No description provided for @contentLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el contenido local. Inténtalo de nuevo.'**
  String get contentLoadError;

  /// No description provided for @strengths.
  ///
  /// In es, this message translates to:
  /// **'Fortalezas tradicionales'**
  String get strengths;

  /// No description provided for @reflectionTip.
  ///
  /// In es, this message translates to:
  /// **'Para reflexionar'**
  String get reflectionTip;

  /// No description provided for @symbolicColor.
  ///
  /// In es, this message translates to:
  /// **'Color simbólico'**
  String get symbolicColor;

  /// No description provided for @symbolicNumber.
  ///
  /// In es, this message translates to:
  /// **'Número simbólico'**
  String get symbolicNumber;

  /// No description provided for @workReading.
  ///
  /// In es, this message translates to:
  /// **'Tarot del trabajo'**
  String get workReading;

  /// No description provided for @workReadingDetail.
  ///
  /// In es, this message translates to:
  /// **'Reflexiona sobre proyectos y colaboración'**
  String get workReadingDetail;

  /// No description provided for @moneyReading.
  ///
  /// In es, this message translates to:
  /// **'Tarot del dinero'**
  String get moneyReading;

  /// No description provided for @moneyReadingDetail.
  ///
  /// In es, this message translates to:
  /// **'Observa tus hábitos con los recursos'**
  String get moneyReadingDetail;

  /// No description provided for @fiveCardReading.
  ///
  /// In es, this message translates to:
  /// **'Tirada de cinco cartas'**
  String get fiveCardReading;

  /// No description provided for @fiveCardReadingDetail.
  ///
  /// In es, this message translates to:
  /// **'Cinco ángulos para una situación'**
  String get fiveCardReadingDetail;

  /// No description provided for @celticCross.
  ///
  /// In es, this message translates to:
  /// **'Cruz celta'**
  String get celticCross;

  /// No description provided for @celticCrossDetail.
  ///
  /// In es, this message translates to:
  /// **'Diez cartas para una exploración amplia'**
  String get celticCrossDetail;

  /// No description provided for @decisionReading.
  ///
  /// In es, this message translates to:
  /// **'Reflexión sobre decisiones'**
  String get decisionReading;

  /// No description provided for @decisionReadingDetail.
  ///
  /// In es, this message translates to:
  /// **'Compara dos perspectivas simbólicas'**
  String get decisionReadingDetail;

  /// No description provided for @customReading.
  ///
  /// In es, this message translates to:
  /// **'Tirada personalizada'**
  String get customReading;

  /// No description provided for @customReadingDetail.
  ///
  /// In es, this message translates to:
  /// **'Elige entre una y diez cartas'**
  String get customReadingDetail;

  /// No description provided for @tarotInstruction.
  ///
  /// In es, this message translates to:
  /// **'Baraja, elige cartas sin repetir y tócalas para revelarlas.'**
  String get tarotInstruction;

  /// No description provided for @cardCount.
  ///
  /// In es, this message translates to:
  /// **'Número de cartas'**
  String get cardCount;

  /// No description provided for @revealCard.
  ///
  /// In es, this message translates to:
  /// **'Ver mi carta'**
  String get revealCard;

  /// No description provided for @shuffleDeck.
  ///
  /// In es, this message translates to:
  /// **'Barajar cartas'**
  String get shuffleDeck;

  /// No description provided for @cardsSelected.
  ///
  /// In es, this message translates to:
  /// **'Cartas elegidas'**
  String get cardsSelected;

  /// No description provided for @reversed.
  ///
  /// In es, this message translates to:
  /// **'Invertida'**
  String get reversed;

  /// No description provided for @favorite.
  ///
  /// In es, this message translates to:
  /// **'Marcar favorita'**
  String get favorite;

  /// No description provided for @saveReading.
  ///
  /// In es, this message translates to:
  /// **'Guardar lectura'**
  String get saveReading;

  /// No description provided for @shareReading.
  ///
  /// In es, this message translates to:
  /// **'Compartir tarjeta'**
  String get shareReading;

  /// No description provided for @savedToJournal.
  ///
  /// In es, this message translates to:
  /// **'Lectura guardada en tu diario'**
  String get savedToJournal;

  /// No description provided for @cardGeneral.
  ///
  /// In es, this message translates to:
  /// **'Como símbolo, {theme} puede invitarte a mirar tu situación desde otro ángulo.'**
  String cardGeneral(Object theme);

  /// No description provided for @cardReversed.
  ///
  /// In es, this message translates to:
  /// **'En posición invertida, {theme} puede señalar algo que conviene revisar con calma.'**
  String cardReversed(Object theme);

  /// No description provided for @cardLove.
  ///
  /// In es, this message translates to:
  /// **'En los vínculos, piensa cómo se expresa {theme} en una conversación honesta.'**
  String cardLove(Object theme);

  /// No description provided for @cardWork.
  ///
  /// In es, this message translates to:
  /// **'En tus proyectos, observa qué lugar ocupa {theme} y qué puedes ajustar.'**
  String cardWork(Object theme);

  /// No description provided for @cardMoney.
  ///
  /// In es, this message translates to:
  /// **'En tus recursos, considera cómo se relaciona {theme} con tus prioridades.'**
  String cardMoney(Object theme);

  /// No description provided for @cardAdvice.
  ///
  /// In es, this message translates to:
  /// **'Pregunta de reflexión: ¿qué aprendizaje encuentras en {theme}?'**
  String cardAdvice(Object theme);

  /// No description provided for @compatibilityIntro.
  ///
  /// In es, this message translates to:
  /// **'Compara dos signos como ejercicio simbólico de reflexión.'**
  String get compatibilityIntro;

  /// No description provided for @firstSign.
  ///
  /// In es, this message translates to:
  /// **'Primer signo'**
  String get firstSign;

  /// No description provided for @secondSign.
  ///
  /// In es, this message translates to:
  /// **'Segundo signo'**
  String get secondSign;

  /// No description provided for @overall.
  ///
  /// In es, this message translates to:
  /// **'General'**
  String get overall;

  /// No description provided for @friendship.
  ///
  /// In es, this message translates to:
  /// **'Amistad'**
  String get friendship;

  /// No description provided for @communication.
  ///
  /// In es, this message translates to:
  /// **'Comunicación'**
  String get communication;

  /// No description provided for @sameElementReflection.
  ///
  /// In es, this message translates to:
  /// **'Compartir elemento puede sugerir afinidades y hábitos semejantes.'**
  String get sameElementReflection;

  /// No description provided for @differentElementReflection.
  ///
  /// In es, this message translates to:
  /// **'Elementos distintos pueden abrir conversaciones y perspectivas nuevas.'**
  String get differentElementReflection;

  /// No description provided for @compatibilityAdvice.
  ///
  /// In es, this message translates to:
  /// **'Escucha lo que la otra persona necesita. Ningún porcentaje define una relación real.'**
  String get compatibilityAdvice;

  /// No description provided for @compatibilityDisclaimer.
  ///
  /// In es, this message translates to:
  /// **'Porcentajes ilustrativos, no mediciones científicas ni predicciones sobre relaciones.'**
  String get compatibilityDisclaimer;

  /// No description provided for @numerologyIntro.
  ///
  /// In es, this message translates to:
  /// **'Explora significados tradicionales de los números a partir de una fecha.'**
  String get numerologyIntro;

  /// No description provided for @chooseBirthDate.
  ///
  /// In es, this message translates to:
  /// **'Elegir fecha de nacimiento'**
  String get chooseBirthDate;

  /// No description provided for @lifePath.
  ///
  /// In es, this message translates to:
  /// **'Número de vida'**
  String get lifePath;

  /// No description provided for @personalYear.
  ///
  /// In es, this message translates to:
  /// **'Número personal del año'**
  String get personalYear;

  /// No description provided for @personalDay.
  ///
  /// In es, this message translates to:
  /// **'Número personal del día'**
  String get personalDay;

  /// No description provided for @howCalculated.
  ///
  /// In es, this message translates to:
  /// **'Cómo se calcula'**
  String get howCalculated;

  /// No description provided for @numerologyMethod.
  ///
  /// In es, this message translates to:
  /// **'Sumamos los dígitos del día, mes y año de nacimiento y reducimos el resultado; conservamos 11, 22 y 33. Para el año personal usamos el año actual; para el día personal añadimos el mes y día actuales. Hay otras tradiciones de cálculo.'**
  String get numerologyMethod;

  /// No description provided for @moonIntro.
  ///
  /// In es, this message translates to:
  /// **'Fases calculadas localmente como aproximación astronómica.'**
  String get moonIntro;

  /// No description provided for @newMoon.
  ///
  /// In es, this message translates to:
  /// **'Luna nueva'**
  String get newMoon;

  /// No description provided for @waxingCrescent.
  ///
  /// In es, this message translates to:
  /// **'Luna creciente'**
  String get waxingCrescent;

  /// No description provided for @firstQuarter.
  ///
  /// In es, this message translates to:
  /// **'Cuarto creciente'**
  String get firstQuarter;

  /// No description provided for @waxingGibbous.
  ///
  /// In es, this message translates to:
  /// **'Gibosa creciente'**
  String get waxingGibbous;

  /// No description provided for @fullMoon.
  ///
  /// In es, this message translates to:
  /// **'Luna llena'**
  String get fullMoon;

  /// No description provided for @waningGibbous.
  ///
  /// In es, this message translates to:
  /// **'Gibosa menguante'**
  String get waningGibbous;

  /// No description provided for @lastQuarter.
  ///
  /// In es, this message translates to:
  /// **'Cuarto menguante'**
  String get lastQuarter;

  /// No description provided for @waningCrescent.
  ///
  /// In es, this message translates to:
  /// **'Luna menguante'**
  String get waningCrescent;

  /// No description provided for @approxIllumination.
  ///
  /// In es, this message translates to:
  /// **'Iluminación aproximada'**
  String get approxIllumination;

  /// No description provided for @nextFullMoon.
  ///
  /// In es, this message translates to:
  /// **'Próxima luna llena'**
  String get nextFullMoon;

  /// No description provided for @nextNewMoon.
  ///
  /// In es, this message translates to:
  /// **'Próxima luna nueva'**
  String get nextNewMoon;

  /// No description provided for @previousMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get nextMonth;

  /// No description provided for @moonApproximation.
  ///
  /// In es, this message translates to:
  /// **'Estimación por ciclo sinódico medio; las fechas reales pueden variar varias horas. Los datos lunares son astronómicos; sus interpretaciones simbólicas son entretenimiento.'**
  String get moonApproximation;

  /// No description provided for @birthChartIntro.
  ///
  /// In es, this message translates to:
  /// **'Una vista simbólica de la rueda zodiacal.'**
  String get birthChartIntro;

  /// No description provided for @sunSign.
  ///
  /// In es, this message translates to:
  /// **'Signo solar'**
  String get sunSign;

  /// No description provided for @addBirthDateInProfile.
  ///
  /// In es, this message translates to:
  /// **'Añade tu fecha en el perfil para ver tu signo solar.'**
  String get addBirthDateInProfile;

  /// No description provided for @birthChartComingSoon.
  ///
  /// In es, this message translates to:
  /// **'El cálculo de Luna, ascendente, casas y planetas requiere un motor astronómico fiable. Llegará en una actualización; no mostramos posiciones inventadas.'**
  String get birthChartComingSoon;

  /// No description provided for @journal.
  ///
  /// In es, this message translates to:
  /// **'Diario astral'**
  String get journal;

  /// No description provided for @journalIntro.
  ///
  /// In es, this message translates to:
  /// **'Tus lecturas y reflexiones, solo en este dispositivo.'**
  String get journalIntro;

  /// No description provided for @newReflection.
  ///
  /// In es, this message translates to:
  /// **'Nueva reflexión'**
  String get newReflection;

  /// No description provided for @writeReflection.
  ///
  /// In es, this message translates to:
  /// **'Escribe lo que quieras recordar...'**
  String get writeReflection;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @exportData.
  ///
  /// In es, this message translates to:
  /// **'Exportar mis datos'**
  String get exportData;

  /// No description provided for @activityCalendar.
  ///
  /// In es, this message translates to:
  /// **'Actividad'**
  String get activityCalendar;

  /// No description provided for @favoriteCards.
  ///
  /// In es, this message translates to:
  /// **'Cartas favoritas'**
  String get favoriteCards;

  /// No description provided for @noFavorites.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes cartas favoritas.'**
  String get noFavorites;

  /// No description provided for @savedReadings.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get savedReadings;

  /// No description provided for @emptyJournal.
  ///
  /// In es, this message translates to:
  /// **'Tu diario está vacío. Guarda una lectura o escribe una reflexión.'**
  String get emptyJournal;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @readMore.
  ///
  /// In es, this message translates to:
  /// **'Leer todo'**
  String get readMore;

  /// No description provided for @editProfile.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get editProfile;

  /// No description provided for @editProfileDetail.
  ///
  /// In es, this message translates to:
  /// **'Nombre, nacimiento y signo'**
  String get editProfileDetail;

  /// No description provided for @notifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notifications;

  /// No description provided for @notificationsDetail.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios opcionales a tu hora'**
  String get notificationsDetail;

  /// No description provided for @notificationsIntro.
  ///
  /// In es, this message translates to:
  /// **'Elige qué recordatorios quieres recibir. Se guardan y programan en este dispositivo.'**
  String get notificationsIntro;

  /// No description provided for @reminderTime.
  ///
  /// In es, this message translates to:
  /// **'Hora inicial'**
  String get reminderTime;

  /// No description provided for @reminderSpacing.
  ///
  /// In es, this message translates to:
  /// **'Las categorías activadas se separan 15 minutos para no llegar juntas. La hora es aproximada según el sistema.'**
  String get reminderSpacing;

  /// No description provided for @disableAllNotifications.
  ///
  /// In es, this message translates to:
  /// **'Desactivar todos los recordatorios'**
  String get disableAllNotifications;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'No se concedió permiso para notificaciones.'**
  String get notificationPermissionDenied;

  /// No description provided for @notificationScheduleError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron programar los recordatorios.'**
  String get notificationScheduleError;

  /// No description provided for @reminderHoroscopeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu horóscopo de hoy'**
  String get reminderHoroscopeTitle;

  /// No description provided for @reminderHoroscopeBody.
  ///
  /// In es, this message translates to:
  /// **'Hay una nueva reflexión simbólica para ti.'**
  String get reminderHoroscopeBody;

  /// No description provided for @reminderTarotTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu carta del día'**
  String get reminderTarotTitle;

  /// No description provided for @reminderTarotBody.
  ///
  /// In es, this message translates to:
  /// **'Descubre un símbolo para reflexionar hoy.'**
  String get reminderTarotBody;

  /// No description provided for @reminderMoonTitle.
  ///
  /// In es, this message translates to:
  /// **'Mira la Luna'**
  String get reminderMoonTitle;

  /// No description provided for @reminderMoonBody.
  ///
  /// In es, this message translates to:
  /// **'Consulta la fase lunar actual.'**
  String get reminderMoonBody;

  /// No description provided for @reminderReflectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Un momento para ti'**
  String get reminderReflectionTitle;

  /// No description provided for @reminderReflectionBody.
  ///
  /// In es, this message translates to:
  /// **'Dedica un instante a escribir una reflexión.'**
  String get reminderReflectionBody;

  /// No description provided for @privacyPolicy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get privacyPolicy;

  /// No description provided for @privacyDetailShort.
  ///
  /// In es, this message translates to:
  /// **'Datos locales y publicidad'**
  String get privacyDetailShort;

  /// No description provided for @terms.
  ///
  /// In es, this message translates to:
  /// **'Términos y condiciones'**
  String get terms;

  /// No description provided for @termsDetail.
  ///
  /// In es, this message translates to:
  /// **'Uso responsable de Astralia'**
  String get termsDetail;

  /// No description provided for @deleteAllData.
  ///
  /// In es, this message translates to:
  /// **'Borrar todos mis datos'**
  String get deleteAllData;

  /// No description provided for @deleteAllConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán perfil, diario, favoritos y recordatorios de este dispositivo. Esta acción no se puede deshacer.'**
  String get deleteAllConfirm;

  /// No description provided for @privacyText1.
  ///
  /// In es, this message translates to:
  /// **'Astralia, de Nova Force Developers, funciona sin cuenta. Nombre, fecha y hora de nacimiento, preferencias, lecturas y reflexiones se guardan en este dispositivo. Puedes exportar el diario y borrar los datos desde Perfil.'**
  String get privacyText1;

  /// No description provided for @privacyText2.
  ///
  /// In es, this message translates to:
  /// **'La aplicación incluye Google AdMob para financiar contenido gratuito. Su SDK puede comunicar a Google dirección IP, identificadores del dispositivo y de publicidad, interacciones con anuncios y datos de diagnóstico para publicidad, medición y prevención del fraude. El contenido personal del diario no se envía a AdMob.'**
  String get privacyText2;

  /// No description provided for @privacyText3.
  ///
  /// In es, this message translates to:
  /// **'Antes de solicitar anuncios, usamos la plataforma de consentimiento de Google cuando corresponde. Puedes revisar tus opciones de privacidad publicitaria desde Perfil cuando estén disponibles. Las notificaciones son locales y opcionales; puedes desactivarlas en cualquier momento.'**
  String get privacyText3;

  /// No description provided for @privacyText4.
  ///
  /// In es, this message translates to:
  /// **'Responsable: Nova Force Developers. Contacto: novaforcelabs@gmail.com. El contenido astral es entretenimiento y reflexión. Consulta la política de privacidad de Google para conocer el tratamiento de datos de sus servicios.'**
  String get privacyText4;

  /// No description provided for @termsText1.
  ///
  /// In es, this message translates to:
  /// **'Astralia ofrece tarot, astrología y numerología como entretenimiento y reflexión personal. No garantiza resultados ni predice hechos.'**
  String get termsText1;

  /// No description provided for @termsText2.
  ///
  /// In es, this message translates to:
  /// **'No uses el contenido para sustituir consejo médico, psicológico, financiero o legal. Toma decisiones importantes con información verificable y profesionales cualificados cuando corresponda.'**
  String get termsText2;

  /// No description provided for @termsText3.
  ///
  /// In es, this message translates to:
  /// **'La aplicación es gratuita y se financia con publicidad. Algunas experiencias pueden ofrecer anuncios voluntarios; siempre habrá contenido diario sin pago ni registro.'**
  String get termsText3;

  /// No description provided for @termsText4.
  ///
  /// In es, this message translates to:
  /// **'Tus notas y lecturas se almacenan localmente. Puedes exportarlas o borrarlas desde Perfil. Las ilustraciones y textos originales de Astralia pertenecen a Nova Force Developers, salvo recursos de terceros identificados por su licencia.'**
  String get termsText4;

  /// No description provided for @greetingName.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String greetingName(Object name);

  /// No description provided for @chooseSign.
  ///
  /// In es, this message translates to:
  /// **'Elige tu signo en Perfil'**
  String get chooseSign;

  /// No description provided for @numberOfDay.
  ///
  /// In es, this message translates to:
  /// **'Número del día'**
  String get numberOfDay;

  /// No description provided for @dailyReflection.
  ///
  /// In es, this message translates to:
  /// **'Reflexión diaria'**
  String get dailyReflection;

  /// No description provided for @advertisement.
  ///
  /// In es, this message translates to:
  /// **'Publicidad'**
  String get advertisement;

  /// No description provided for @adPrivacyChoices.
  ///
  /// In es, this message translates to:
  /// **'Opciones de publicidad'**
  String get adPrivacyChoices;

  /// No description provided for @adPrivacyChoicesDetail.
  ///
  /// In es, this message translates to:
  /// **'Revisa o cambia tu consentimiento'**
  String get adPrivacyChoicesDetail;

  /// No description provided for @adPrivacyUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron abrir las opciones de publicidad.'**
  String get adPrivacyUnavailable;

  /// No description provided for @extendedReflection.
  ///
  /// In es, this message translates to:
  /// **'Ver anuncio para ampliar la reflexión'**
  String get extendedReflection;

  /// No description provided for @extendedReflectionText.
  ///
  /// In es, this message translates to:
  /// **'Toma {theme} como un hilo para mirar tu situación con más detalle. Primero distingue los hechos que conoces de las suposiciones que podrían estar completando la historia. Después observa qué emoción aparece y qué necesidad intenta señalarte. Si hay otras personas implicadas, imagina una conversación en la que puedas escuchar sin dejar de expresar tus propios límites. En proyectos y recursos, compara lo urgente con lo importante antes de actuar. Escribe dos alternativas posibles, una ventaja y un costo de cada una, y elige un paso pequeño que puedas revisar más adelante. La carta no decide por ti: su valor está en las preguntas que te ayuda a formular.'**
  String extendedReflectionText(Object theme);

  /// No description provided for @horoscopeFacets.
  ///
  /// In es, this message translates to:
  /// **'Tu lectura en cinco facetas'**
  String get horoscopeFacets;

  /// No description provided for @relationshipsFacet.
  ///
  /// In es, this message translates to:
  /// **'Vínculos'**
  String get relationshipsFacet;

  /// No description provided for @growthFacet.
  ///
  /// In es, this message translates to:
  /// **'Crecimiento personal'**
  String get growthFacet;

  /// No description provided for @extendedHoroscope.
  ///
  /// In es, this message translates to:
  /// **'Lectura ampliada'**
  String get extendedHoroscope;

  /// No description provided for @unlockHoroscopeExtras.
  ///
  /// In es, this message translates to:
  /// **'Ver anuncio para ampliar la lectura y descubrir números simbólicos'**
  String get unlockHoroscopeExtras;

  /// No description provided for @openHoroscopeExtras.
  ///
  /// In es, this message translates to:
  /// **'Ampliar lectura y descubrir números simbólicos'**
  String get openHoroscopeExtras;

  /// No description provided for @symbolicNumbersTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus números simbólicos de hoy'**
  String get symbolicNumbersTitle;

  /// No description provided for @symbolicNumbersDisclaimer.
  ///
  /// In es, this message translates to:
  /// **'Son símbolos de numerología para reflexión y entretenimiento. No tienen capacidad predictiva ni valor económico.'**
  String get symbolicNumbersDisclaimer;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
