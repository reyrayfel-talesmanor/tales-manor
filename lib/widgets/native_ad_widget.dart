import 'dart:io';

import 'package:flutter/material.dart';
import 'package:startapp_sdk/startapp.dart';

import '../core/theme.dart';

class NativeAdWidget extends StatefulWidget {
  final bool enabled;

  const NativeAdWidget({
    super.key,
    this.enabled = true,
  });

  @override
  State<NativeAdWidget> createState() => _NativeAdWidgetState();
}

class _NativeAdWidgetState extends State<NativeAdWidget> {
  final StartAppSdk _sdk = StartAppSdk();

  StartAppNativeAd? _ad;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) _loadAd();
  }

  @override
  void didUpdateWidget(covariant NativeAdWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.enabled && !oldWidget.enabled) {
      _loadAd();
    }
  }

  Future<void> _loadAd() async {
    if (!Platform.isAndroid || !widget.enabled || _loading || _ad != null) {
      return;
    }

    _loading = true;

    try {
      final ad = await _sdk.loadNativeAd(
        onAdImpression: () {
          debugPrint('Start.io Native mendapat impression.');
        },
        onAdClicked: () {
          debugPrint('Start.io Native diklik.');
        },
      );

      if (!mounted || !widget.enabled) {
        ad.dispose();
        return;
      }

      setState(() {
        _ad = ad;
      });

      debugPrint('Start.io Native berhasil dimuat.');
    } catch (e) {
      debugPrint('Start.io Native gagal dimuat: $e');
    } finally {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _ad == null) {
      return const SizedBox.shrink();
    }

    final ad = _ad!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            color: ManorColors.charcoal,
            border: Border.all(
              color: ManorColors.gold.withValues(alpha: 0.45),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: StartAppNative(
            ad,
            (context, setState, nativeAd) {
              final imageUrl = nativeAd.imageUrl;
              final title = nativeAd.title ?? 'Sponsored';
              final description = nativeAd.description ?? '';
              final action = nativeAd.callToAction ?? 'Learn More';

              return Container(
                color: ManorColors.charcoal,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    if (imageUrl != null && imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Image.network(
                          imageUrl,
                          width: 88,
                          height: 112,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _imagePlaceholder(),
                        ),
                      )
                    else
                      _imagePlaceholder(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: ManorColors.gold.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'IKLAN',
                              style: TextStyle(
                                color: ManorColors.goldSoft,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: ManorTheme.display(
                              size: 15,
                            ).copyWith(color: ManorColors.ivory),
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: ManorTheme.body(
                                size: 11,
                                color: ManorColors.muted,
                              ),
                            ),
                          ],
                          const SizedBox(height: 7),
                          Text(
                            action,
                            maxLines: 1,
                            style: const TextStyle(
                              color: ManorColors.goldSoft,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
            width: double.infinity,
            height: 136,
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 88,
      height: 112,
      decoration: BoxDecoration(
        color: ManorColors.burgundy,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Icon(
        Icons.auto_stories,
        color: ManorColors.goldSoft,
        size: 34,
      ),
    );
  }
}
