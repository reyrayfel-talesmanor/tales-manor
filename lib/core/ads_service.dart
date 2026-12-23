
import 'dart:async';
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

      await _startAppSdk.setTestAdsEnabled(false);
      debugPrint('Start.io mode produksi aktif.');
    } catch (e) {
      debugPrint('Start.io gagal diperiksa: $e');
    }
  }

  static bool get startIoChecked => _startIoChecked;
  static String get startIoVersion => _startIoVersion;

  static bool _initialized = false;
  static bool _loadingInterstitial = false;
  static bool _showingInterstitial = false;

  static StartAppInterstitialAd? _startIoInterstitial;

  static StartAppRewardedVideoAd? _startIoRewarded;
  static bool _loadingRewarded = false;
  static bool _showingRewarded = false;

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
      debugPrint('Ads service berhasil diinisialisasi.');

      if (Platform.isAndroid) {
        _loadStartIoInterstitial();
      }
    } catch (e) {
      debugPrint('Ads service init error: $e');
    }
  }

  static bool get isReady => _initialized;

  // ---------- Start.io Interstitial ----------

  static Future<void> _loadStartIoInterstitial() async {
    if (!Platform.isAndroid ||
        !_initialized ||
        _loadingInterstitial ||
        _showingInterstitial ||
        _startIoInterstitial != null) {
      return;
    }

    _loadingInterstitial = true;

    try {
      late StartAppInterstitialAd ad;

      ad = await _startAppSdk.loadInterstitialAd(
        onAdDisplayed: () {
          _lastShownAt = DateTime.now();
          _chaptersSinceLastAd = 0;

          debugPrint('Start.io interstitial berhasil ditampilkan.');
        },
        onAdNotDisplayed: () {
          debugPrint(
            'Start.io interstitial tidak berhasil ditampilkan.',
          );

          _finishStartIoInterstitial(ad);
        },
        onAdHidden: () {
          debugPrint('Start.io interstitial ditutup.');
          _finishStartIoInterstitial(ad);
        },
        onAdClicked: () {
          debugPrint('Start.io interstitial diklik.');
        },
        onAdImpression: () {
          debugPrint(
            'Start.io interstitial mendapat impression.',
          );
        },
      );

      _startIoInterstitial = ad;

      debugPrint('Start.io interstitial berhasil dimuat.');

      _tryShowInterstitial();
    } catch (e) {
      debugPrint('Start.io interstitial gagal dimuat: $e');
    } finally {
      _loadingInterstitial = false;
    }
  }

  static void _finishStartIoInterstitial(
    StartAppInterstitialAd ad,
  ) {
    if (!_showingInterstitial) return;

    _showingInterstitial = false;

    if (identical(_startIoInterstitial, ad)) {
      _startIoInterstitial = null;
    }

    ad.dispose();

    _loadStartIoInterstitial();
  }

  // ---------- Start.io Rewarded Video ----------

  static Future<bool> showRewardedVideo({
    required VoidCallback onVideoCompleted,
  }) async {
    if (!Platform.isAndroid ||
        !_initialized ||
        _loadingRewarded ||
        _showingRewarded) {
      debugPrint('Rewarded Video belum bisa dijalankan.');
      return false;
    }

    _loadingRewarded = true;

    StartAppRewardedVideoAd? ad;
    final completer = Completer<bool>();

    bool completed = false;
    bool finished = false;

    void finish(bool result) {
      if (finished) return;

      finished = true;
      _showingRewarded = false;

      if (ad != null) {
        if (identical(_startIoRewarded, ad)) {
          _startIoRewarded = null;
        }

        ad!.dispose();
      }

      if (!completer.isCompleted) {
        completer.complete(result);
      }
    }

    try {
      ad = await _startAppSdk.loadRewardedVideoAd(
        onVideoCompleted: () {
          if (completed || finished) return;

          completed = true;

          debugPrint(
            'Rewarded Video selesai. Reward diberikan.',
          );

          try {
            onVideoCompleted();
          } catch (e) {
            debugPrint('Reward callback error: $e');
          }

          finish(true);
        },
        onAdNotDisplayed: () {
          debugPrint(
            'Rewarded Video gagal ditampilkan.',
          );

          finish(false);
        },
        onAdHidden: () {
          debugPrint('Rewarded Video ditutup.');

          // Menutup iklan bukan berarti video selesai.
          finish(completed);
        },
        onAdDisplayed: () {
          debugPrint(
            'Rewarded Video mulai ditampilkan.',
          );
        },
      );

      _startIoRewarded = ad;
      _showingRewarded = true;

      final shown = await ad.show();

      if (!shown) {
        debugPrint(
          'Rewarded Video tidak berhasil diputar.',
        );

        finish(false);
        return await completer.future;
      }

      // Tunggu video selesai atau iklan ditutup.
      // show() saja bukan bukti bahwa video selesai.
      return await completer.future.timeout(
        const Duration(minutes: 3),
        onTimeout: () {
          debugPrint('Rewarded Video melewati batas waktu.');
          finish(false);
          return false;
        },
      );
    } catch (e) {
      debugPrint('Rewarded Video error: $e');

      finish(false);
      return false;
    } finally {
      _loadingRewarded = false;
    }
  }

  // ---------- Chapter Tracking ----------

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

    if (_chaptersSinceLastAd < _chaptersBetweenAds) {
      return;
    }

    final now = DateTime.now();

    if (_lastShownAt != null &&
        now.difference(_lastShownAt!) < _minInterval) {
      return;
    }

    final ad = _startIoInterstitial;

    if (ad == null) {
      _loadStartIoInterstitial();
      return;
    }

    _startIoInterstitial = null;
    _showingInterstitial = true;

    ad.show().then((shown) {
      debugPrint('Start.io show() result: $shown');

      if (!shown) {
        debugPrint(
          'Start.io tidak dapat menampilkan iklan.',
        );

        _finishStartIoInterstitial(ad);
      }
    }).catchError((error) {
      debugPrint(
        'Start.io gagal menampilkan interstitial: $error',
      );

      _finishStartIoInterstitial(ad);
    });
  }
}
