package com.talesmanor.app

import android.content.Context
import android.view.LayoutInflater
import android.view.View
import android.widget.ImageView
import android.widget.TextView
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin

class ListTileNativeAdFactory(
    private val context: Context
) : GoogleMobileAdsPlugin.NativeAdFactory {

    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        val adView = LayoutInflater.from(context)
            .inflate(R.layout.list_tile_native_ad, null) as NativeAdView

        val smallLabel = adView.findViewById<TextView>(
            R.id.native_ad_label_small
        )
        val largeLabel = adView.findViewById<TextView>(
            R.id.native_ad_label_large
        )
        val iconView = adView.findViewById<ImageView>(
            R.id.native_ad_icon
        )

        val icon = nativeAd.icon
        if (icon != null) {
            smallLabel.visibility = View.VISIBLE
            largeLabel.visibility = View.INVISIBLE
            iconView.setImageDrawable(icon.drawable)
        } else {
            smallLabel.visibility = View.INVISIBLE
            largeLabel.visibility = View.VISIBLE
        }
        adView.iconView = iconView

        val headlineView = adView.findViewById<TextView>(
            R.id.native_ad_headline
        )
        headlineView.text = nativeAd.headline
        adView.headlineView = headlineView

        val bodyView = adView.findViewById<TextView>(
            R.id.native_ad_body
        )
        bodyView.text = nativeAd.body
        bodyView.visibility =
            if (nativeAd.body.isNullOrEmpty()) View.GONE else View.VISIBLE
        adView.bodyView = bodyView

        adView.setNativeAd(nativeAd)
        return adView
    }
}
