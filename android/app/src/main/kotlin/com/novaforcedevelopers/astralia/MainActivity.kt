package com.novaforcedevelopers.astralia

import android.content.Context
import android.graphics.Color
import android.view.View
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin
import io.flutter.plugins.googlemobileads.NativeAdFactory

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        GoogleMobileAdsPlugin.registerNativeAdFactory(
            flutterEngine,
            "astraliaNative",
            AstraliaNativeAdFactory(this)
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(flutterEngine, "astraliaNative")
        super.cleanUpFlutterEngine(flutterEngine)
    }
}

private class AstraliaNativeAdFactory(private val context: Context) : NativeAdFactory {
    override fun createNativeAd(nativeAd: NativeAd, customOptions: Map<String, Any>?): NativeAdView {
        val density = context.resources.displayMetrics.density
        val padding = (14 * density).toInt()
        val adView = NativeAdView(context)
        adView.setBackgroundColor(Color.rgb(19, 13, 36))
        val column = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(padding, padding, padding, padding)
        }
        val attribution = TextView(context).apply {
            text = "Ad"
            setTextColor(Color.rgb(245, 217, 139))
            textSize = 11f
        }
        val headline = TextView(context).apply {
            text = nativeAd.headline
            setTextColor(Color.rgb(245, 240, 255))
            textSize = 17f
            maxLines = 2
        }
        val body = TextView(context).apply {
            text = nativeAd.body ?: ""
            setTextColor(Color.rgb(169, 160, 188))
            textSize = 12f
            maxLines = 2
            visibility = if (nativeAd.body == null) View.GONE else View.VISIBLE
        }
        val callToAction = Button(context).apply {
            text = nativeAd.callToAction ?: ""
            isAllCaps = false
            visibility = if (nativeAd.callToAction == null) View.GONE else View.VISIBLE
        }
        column.addView(attribution)
        column.addView(headline)
        column.addView(body)
        column.addView(callToAction)
        adView.addView(column)
        adView.headlineView = headline
        adView.bodyView = body
        adView.callToActionView = callToAction
        adView.setNativeAd(nativeAd)
        return adView
    }
}
