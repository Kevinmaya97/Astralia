import 'package:astralia/app/router/app_router.dart';
import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/features/ads/data/ad_service.dart';
import 'package:astralia/shared/providers/locale_provider.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AstraliaApp extends ConsumerStatefulWidget {
  const AstraliaApp({super.key});

  @override
  ConsumerState<AstraliaApp> createState() => _AstraliaAppState();
}

class _AstraliaAppState extends ConsumerState<AstraliaApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => AdService.instance.initialize(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Astralia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: ref.watch(appRouterProvider),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
    );
  }
}
