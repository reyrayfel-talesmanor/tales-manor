import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Deteksi perangkat TV: Fire TV (AFT*), Android TV, Google TV, serta
/// perangkat apa pun yang tidak punya layar sentuh.
///
/// Sumber data:
/// 1. MethodChannel `talesmanor/tv` (MainActivity: leanback / television /
///    model AFT* / hasSystemFeature touchscreen).
/// 2. Fallback: ukuran layar lanskap lebar (>= 900 px) dianggap TV.
class Tv {
  Tv._();

  static const MethodChannel _channel = MethodChannel('talesmanor/tv');

  static bool _isTv = false;
  static bool _hasTouch = true;
  static bool _initialized = false;

  /// Dipanggil sekali saat startup, sebelum UI dibuat.
  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    if (!Platform.isAndroid) {
      _isTv = false;
      _hasTouch = true;
      return;
    }

    try {
      final tv = await _channel.invokeMethod<bool>('isTv');
      final touch = await _channel.invokeMethod<bool>('hasTouch');
      _isTv = tv ?? false;
      _hasTouch = touch ?? true;
      debugPrint('Tv.init isTv=$_isTv hasTouch=$_hasTouch');
    } catch (e) {
      // Channel tidak tersedia (mis. unit test) → pakai deteksi ukuran layar.
      debugPrint('Tv.init channel error: $e');
      _isTv = false;
      _hasTouch = true;
    }
  }

  /// `true` bila perangkat ini adalah TV (Fire TV / Android TV).
  static bool get isTv => _isTv;

  /// `true` bila layar sentuh tersedia.
  static bool get hasTouch => _hasTouch;

  /// `true` bila input utama adalah remote/keyboard (TV atau tanpa touch).
  static bool get isTvLike => _isTv || !_hasTouch;

  /// Diperbarui oleh [DpadScope] setiap ada tombol remote/keyboard ditekan.
  static final ValueNotifier<bool> remoteActive = ValueNotifier<bool>(false);

  /// Label fokus terakhir (debug/QA).
  static final ValueNotifier<String> lastFocusLabel = ValueNotifier<String>('');

  /// Hanya untuk unit test: paksa mode TV.
  @visibleForTesting
  static void debugSetTv(bool value, {bool hasTouch = false}) {
    _isTv = value;
    _hasTouch = hasTouch;
    _initialized = true;
  }
}
