import 'dart:async';
import 'dart:io';

import 'package:astralia/core/utils/astral_math.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum RewardResult { earned, unavailable, dismissed }

abstract final class AdUnits {
  static const _androidNative = String.fromEnvironment(
    'ADMOB_ANDROID_NATIVE_ID',
  );
  static const _androidInterstitial = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL_ID',
  );
  static const _androidRewarded = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED_ID',
  );
  static const _iosNative = String.fromEnvironment('ADMOB_IOS_NATIVE_ID');
  static const _iosInterstitial = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL_ID',
  );
  static const _iosRewarded = String.fromEnvironment('ADMOB_IOS_REWARDED_ID');

  static String get native => Platform.isAndroid
      ? (kReleaseMode
            ? _androidNative
            : 'ca-app-pub-3940256099942544/2247696110')
      : (kReleaseMode ? _iosNative : 'ca-app-pub-3940256099942544/3986624511');
  static String get interstitial => Platform.isAndroid
      ? (kReleaseMode
            ? _androidInterstitial
            : 'ca-app-pub-3940256099942544/1033173712')
      : (kReleaseMode
            ? _iosInterstitial
            : 'ca-app-pub-3940256099942544/4411468910');
  static String get rewarded => Platform.isAndroid
      ? (kReleaseMode
            ? _androidRewarded
            : 'ca-app-pub-3940256099942544/5224354917')
      : (kReleaseMode
            ? _iosRewarded
            : 'ca-app-pub-3940256099942544/1712485313');
}

class AdService {
  AdService._();
  static final instance = AdService._();

  final canLoadAds = ValueNotifier<bool>(false);
  final privacyOptionsRequired = ValueNotifier<bool>(false);
  bool _started = false;
  bool _sdkReady = false;
  int _completedActivities = 0;

  bool get supported => Platform.isAndroid || Platform.isIOS;

  Future<void> initialize() async {
    if (_started || !supported) return;
    _started = true;
    final result = Completer<void>();
    final params = ConsentRequestParameters();
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        try {
          privacyOptionsRequired.value =
              await ConsentInformation.instance
                  .getPrivacyOptionsRequirementStatus() ==
              PrivacyOptionsRequirementStatus.required;
          ConsentForm.loadAndShowConsentFormIfRequired((error) async {
            await _updateConsent();
            if (!result.isCompleted) result.complete();
          });
        } catch (_) {
          await _updateConsent();
          if (!result.isCompleted) result.complete();
        }
      },
      (error) async {
        // UMP may retain a prior valid decision when offline.
        await _updateConsent();
        if (!result.isCompleted) result.complete();
      },
    );
    await result.future.timeout(const Duration(seconds: 20), onTimeout: () {});
  }

  Future<void> _updateConsent() async {
    try {
      final canRequest = await ConsentInformation.instance.canRequestAds();
      if (canRequest && !_sdkReady) {
        await MobileAds.instance.initialize();
        _sdkReady = true;
      }
      canLoadAds.value = canRequest && _sdkReady;
    } catch (_) {
      canLoadAds.value = false;
    }
  }

  Future<bool> showPrivacyOptions() async {
    if (!supported || !privacyOptionsRequired.value) return false;
    final result = Completer<bool>();
    ConsentForm.showPrivacyOptionsForm((error) {
      if (!result.isCompleted) result.complete(error == null);
    });
    final shown = await result.future.timeout(
      const Duration(seconds: 20),
      onTimeout: () => false,
    );
    await _updateConsent();
    return shown;
  }

  void markActivityComplete() => _completedActivities++;

  Future<void> maybeShowInterstitial(SharedPreferences prefs) async {
    if (!canLoadAds.value ||
        AdUnits.interstitial.isEmpty ||
        _completedActivities < 3) {
      return;
    }
    final today = dayKey(DateTime.now());
    final count = prefs.getString('ad_day') == today
        ? prefs.getInt('ad_interstitial_count') ?? 0
        : 0;
    if (count >= 2) return;
    final last = prefs.getInt('ad_last_interstitial') ?? 0;
    if (DateTime.now().millisecondsSinceEpoch - last <
        const Duration(minutes: 15).inMilliseconds) {
      return;
    }
    _completedActivities = 0;
    final result = Completer<void>();
    InterstitialAd.load(
      adUnitId: AdUnits.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!result.isCompleted) result.complete();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!result.isCompleted) result.complete();
            },
          );
          prefs.setString('ad_day', today);
          prefs.setInt('ad_interstitial_count', count + 1);
          prefs.setInt(
            'ad_last_interstitial',
            DateTime.now().millisecondsSinceEpoch,
          );
          ad.show();
        },
        onAdFailedToLoad: (error) {
          if (!result.isCompleted) result.complete();
        },
      ),
    );
    await result.future.timeout(const Duration(seconds: 30), onTimeout: () {});
  }

  Future<RewardResult> showRewarded() async {
    if (!canLoadAds.value || AdUnits.rewarded.isEmpty) {
      return RewardResult.unavailable;
    }
    final result = Completer<RewardResult>();
    var earned = false;
    RewardedAd.load(
      adUnitId: AdUnits.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!result.isCompleted) {
                result.complete(
                  earned ? RewardResult.earned : RewardResult.dismissed,
                );
              }
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!result.isCompleted) {
                result.complete(RewardResult.unavailable);
              }
            },
          );
          ad.show(onUserEarnedReward: (ad, reward) => earned = true);
        },
        onAdFailedToLoad: (error) {
          if (!result.isCompleted) result.complete(RewardResult.unavailable);
        },
      ),
    );
    return result.future.timeout(
      const Duration(seconds: 45),
      onTimeout: () => RewardResult.unavailable,
    );
  }
}
