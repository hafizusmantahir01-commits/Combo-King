import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config.dart';

/// Google AdMob rewarded ads with the Google consent form (GDPR / UMP).
/// Ad unit ids live in config.dart. They are Google's TEST ids until you put your own.
class Ads {
  static RewardedAd? _ad;
  static bool _loading = false;
  static bool _initDone = false;

  static bool get supported => Platform.isAndroid || Platform.isIOS;
  static bool get ready => _ad != null;

  static String get _unitId => Platform.isIOS ? kRewardedIos : kRewardedAndroid;

  /// Asks for consent where the law requires it, then starts the SDK and preloads one ad.
  static Future<void> init() async {
    if (!supported || _initDone) return;
    _initDone = true;
    final done = Completer<void>();
    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          try {
            ConsentForm.loadAndShowConsentFormIfRequired((FormError? e) {
              if (!done.isCompleted) done.complete();
            });
          } catch (_) {
            if (!done.isCompleted) done.complete();
          }
        },
        (FormError e) {
          if (!done.isCompleted) done.complete();
        },
      );
      await done.future.timeout(const Duration(seconds: 12), onTimeout: () {});
    } catch (_) {}
    try {
      if (await ConsentInformation.instance.canRequestAds()) {
        await MobileAds.instance.initialize();
        _load();
      }
    } catch (_) {}
  }

  static void _load() {
    if (_loading || _ad != null) return;
    _loading = true;
    RewardedAd.load(
      adUnitId: _unitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loading = false;
        },
        onAdFailedToLoad: (err) {
          _ad = null;
          _loading = false;
          Future.delayed(const Duration(seconds: 30), _load);
        },
      ),
    );
  }

  /// Shows a rewarded ad. Completes with true only if the player watched it to the end.
  static Future<bool> showRewarded() async {
    final ad = _ad;
    if (ad == null) {
      _load();
      return false;
    }
    _ad = null;
    final result = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!result.isCompleted) result.complete(earned);
        _load();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        if (!result.isCompleted) result.complete(false);
        _load();
      },
    );
    ad.show(onUserEarnedReward: (_, __) => earned = true);
    return result.future;
  }

  /// True for players (e.g. in Europe) who must be able to change their ad consent in Settings.
  static Future<bool> get privacyOptionsRequired async {
    try {
      return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  static Future<void> showPrivacyOptions(BuildContext context) async {
    if (!supported) return;
    try {
      ConsentForm.showPrivacyOptionsForm((FormError? e) {});
    } catch (_) {}
  }
}
