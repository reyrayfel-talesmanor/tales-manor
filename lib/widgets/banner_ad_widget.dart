import 'package:flutter/material.dart';
import 'package:startapp_sdk/startapp.dart';

import '../core/theme.dart';

/// Banner Start.io untuk halaman TALES MANOR.
class BannerAdWidget extends StatefulWidget {
  final bool enabled;

  const BannerAdWidget({super.key, this.enabled = true});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  final StartAppSdk _sdk = StartAppSdk();

  StartAppBannerAd? _bannerAd;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) _loadBanner();
  }

  @override
  void didUpdateWidget(covariant BannerAdWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.enabled && !oldWidget.enabled) {
      _loadBanner();
    }
  }

  Future<void> _loadBanner() async {
    if (_loading || _bannerAd != null || !widget.enabled) return;

    _loading = true;

    try {
      final ad = await _sdk.loadBannerAd(StartAppBannerType.BANNER);

      if (!mounted) return;

      setState(() {
        _bannerAd = ad;
      });
    } catch (error) {
      debugPrint('Start.io banner gagal dimuat: $error');
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      color: ManorColors.charcoal,
      alignment: Alignment.center,
      child: StartAppBanner(_bannerAd!),
    );
  }
}
