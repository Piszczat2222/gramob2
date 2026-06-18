import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  AdService({this.enabled = true});

  static const testAppId = 'ca-app-pub-8285293294164778~6801263941';
  static const rewardedUnitId = 'ca-app-pub-8285293294164778/5683623394';
  static const interstitialUnitId = 'ca-app-pub-8285293294164778/8977101227';

  final bool enabled;
  RewardedAd? _rewardedAd;
  InterstitialAd? _interstitialAd;
  DateTime _lastInterstitialAt = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> initialize() async {
    if (!enabled || kIsWeb) {
      return;
    }
    await MobileAds.instance.initialize();
    loadRewarded();
    loadInterstitial();
  }

  void loadRewarded() {
    if (!enabled || kIsWeb) {
      return;
    }

    RewardedAd.load(
      adUnitId: rewardedUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (_) {
          _rewardedAd = null;
        },
      ),
    );
  }

  Future<bool> showRewarded() {
    final completer = Completer<bool>();
    final ad = _rewardedAd;
    if (!enabled || kIsWeb || ad == null) {
      return Future.value(false);
    }

    _rewardedAd = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadRewarded();
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        loadRewarded();
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      },
    );

    ad.show(
      onUserEarnedReward: (ad, reward) {
        if (!completer.isCompleted) {
          completer.complete(true);
        }
      },
    );
    return completer.future;
  }

  void loadInterstitial() {
    if (!enabled || kIsWeb) {
      return;
    }

    InterstitialAd.load(
      adUnitId: interstitialUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (_) {
          _interstitialAd = null;
        },
      ),
    );
  }

  void onGameOver() {
    maybeShowInterstitial();
  }

  void maybeShowInterstitial() {
    final ad = _interstitialAd;
    final now = DateTime.now();
    final enoughTimePassed = now.difference(_lastInterstitialAt).inMinutes >= 4;
    if (!enabled || kIsWeb || ad == null || !enoughTimePassed) {
      return;
    }

    _interstitialAd = null;
    _lastInterstitialAt = now;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        loadInterstitial();
      },
    );
    ad.show();
  }

  Future<void> dispose() async {
    await _rewardedAd?.dispose();
    await _interstitialAd?.dispose();
  }
}
