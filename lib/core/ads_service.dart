import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:startapp_sdk/startapp.dart';

class AdIds {
  static const String bannerUnitId =
      'ca-app-pub-6762612124671787/7498519824';

  static const String interstitialUnitId =
      'ca-app-pub-6762612124671787/5770505184';

  static const String nativeUnitId =
      'ca-app-pub-6762612124671787/4265851825';

  static const String appOpenUnitId =
      'ca-app-pub-6762612124671787/5438498547';
}

class AdsService {
  static final StartAppSdk _startAppSdk = StartAppSdk();
  static bool _startIoChecked = false;
  static String _startIoVersion = 'Belum diperiksa';

  static Future<void> testStartIoConnection() async {
    if (!Platform.isAndroid || _startIoChecked) return;

    try {
      final version = await _startAppSdk.getSdkVersion();
      _startIoVersion = version.toString();
      _startIoChecked = true;
      debugPrint('Start.io SDK terhubung. Versi: $_startIoVersion');
      await _startAppSdk.setTestAdsEnabled(true);
      debugPrint('Start.io mode pengujian aktif.');
    } catch (e) {
      debugPrint('Start.io gagal diperiksa: $e');
    }
  }

  static bool get startIoChecked => _startIoChecked;
  static String get startIoVersion => _startIoVersion;

  static bool _initialized = false;
  static InterstitialAd? _interstitial;
  static bool _loadingInterstitial = false;
  static bool _showingInterstitial = false;

  static int _chaptersSinceLastAd = 0;
  static DateTime? _lastShownAt;

  static const int _chaptersBetweenAds = 4;
  static const Duration _minInterval = Duration(minutes: 6);

  static final Set<String> _countedChapters = {};

  static Future<void> init() async {
    if (_initialized) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;

    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      debugPrint('AdMob berhasil diinisialisasi.');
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
          debugPrint('Interstitial berhasil dimuat.');
          _tryShowInterstitial();
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          debugPrint('Interstitial gagal dimuat: $error');
        },
      ),
    );
  }

  static void onChapterOpened(
    String storyId,
    int chapterNumber,
  ) {
    if (!_initialized) return;

    final key = '$storyId:$chapterNumber';
    if (!_countedChapters.add(key)) return;

    _chaptersSinceLastAd++;

    debugPrint(
      'Bab unik dibuka: '
      '$_chaptersSinceLastAd/$_chaptersBetweenAds',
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
