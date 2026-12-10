import 'dart:io';

import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/features/ads/data/ad_service.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

class NativeAdSlot extends StatefulWidget {
  const NativeAdSlot({super.key});
  @override
  State<NativeAdSlot> createState() => _NativeAdSlotState();
}

class _NativeAdSlotState extends State<NativeAdSlot> {
  NativeAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    AdService.instance.canLoadAds.addListener(_tryLoad);
    _tryLoad();
  }

  void _tryLoad() {
    if (!AdService.instance.canLoadAds.value) {
      final previous = _ad;
      _ad = null;
      if (_loaded && mounted) setState(() => _loaded = false);
      previous?.dispose();
      return;
    }
    if (_ad != null ||
        AdUnits.native.isEmpty ||
        !(Platform.isAndroid || Platform.isIOS)) {
      return;
    }
    _ad = NativeAd(
      adUnitId: AdUnits.native,
      factoryId: 'astraliaNative',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _ad = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    AdService.instance.canLoadAds.removeListener(_tryLoad);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Semantics(
      label: l.advertisement,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.advertisement.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 11,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 176,
                width: double.infinity,
                child: AdWidget(ad: _ad!),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
