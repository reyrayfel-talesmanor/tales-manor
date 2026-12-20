import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdIds {
  static const String androidBannerTest =
      'ca-app-pub-3940256099942544/6300978111';

  static const String androidInterstitialTest =
      'ca-app-pub-3940256099942544/1033173712';

  static const String bannerUnitId = androidBannerTest;
  static const String interstitialUnitId = androidInterstitialTest;
}

class AdsService {
  static bool _initialized = false;
  static InterstitialAd? _interstitial;
  static bool _loadingInterstitial = false;
  static bool _showingInterstitial = false;

  static int _chaptersSinceLastAd = 0;
  static DateTime? _lastShownAt;

  static const int _chaptersBetweenAds = 4;
  static const Duration _minInterval = Duration(minutes: 6);

  // Mencegah bab yang sama dihitung berkali-kali.
  static final Set<String> _countedChapters = {};

  static Future<void> init() async {
    if (_initialized) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;

    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      _loadInterstitial();
    } catch (e) {
      debugPrint('AdMob init error: $e');
    }
  }

  static bool get isReady => _initialized;

  static void _loadInterstitial() {
    if (!_initialized ||
        _loadingInterstitial ||
        _interstitial != null) {
      return;
    }

    _loadingInterstitial = true;

    InterstitialAd.load(
      adUnitId: AdIds.interstitialUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          _loadingInterstitial = false;
          _tryShowInterstitial();
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          debugPrint('Interstitial load failed: $error');
        },
      ),
    );
  }

  /// Dipanggil ketika bab dibuka.
  /// Setiap kombinasi cerita dan nomor bab hanya dihitung sekali.
  static void onChapterOpened(String storyId, int chapterNumber) {
    if (!_initialized) return;

    final key = '$storyId:$chapterNumber';

    if (!_countedChapters.add(key)) return;

    _chaptersSinceLastAd++;
    debugPrint(
      'Bab unik dibuka: $_chaptersSinceLastAd/$_chaptersBetweenAds',
    );

    _tryShowInterstitial();
  }

  static void _tryShowInterstitial() {
    if (!_initialized || _showingInterstitial) return;

    if (_chaptersSinceLastAd < _chaptersBetweenAds) return;

    final now = DateTime.now();

    if (_lastShownAt != null &&
        now.difference(_lastShownAt!) < _minInterval) {
      return;
    }

    final ad = _interstitial;

    if (ad == null) {
      _loadInterstitial();
      return;
    }

    _interstitial = null;
    _showingInterstitial = true;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _lastShownAt = DateTime.now();
        _chaptersSinceLastAd = 0;
        debugPrint('Interstitial berhasil ditampilkan.');
      },
      onAdDismissedFullScreenContent: (ad) {
        _showingInterstitial = false;
        ad.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _showingInterstitial = false;
        debugPrint('Interstitial gagal ditampilkan: $error');
        ad.dispose();
        _loadInterstitial();
      },
    );

    ad.show();
  }
}
