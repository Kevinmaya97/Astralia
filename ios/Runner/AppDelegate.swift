import Flutter
import UIKit
import google_mobile_ads
import GoogleMobileAds

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    FLTGoogleMobileAdsPlugin.registerNativeAdFactory(
      engineBridge.pluginRegistry,
      factoryId: "astraliaNative",
      nativeAdFactory: AstraliaNativeAdFactory()
    )
  }
}

final class AstraliaNativeAdFactory: NSObject, FLTNativeAdFactory {
  func createNativeAd(_ nativeAd: GADNativeAd,
                      customOptions: [AnyHashable: Any]? = nil) -> GADNativeAdView? {
    let adView = GADNativeAdView(frame: CGRect(x: 0, y: 0, width: 320, height: 160))
    adView.backgroundColor = UIColor(red: 19/255, green: 13/255, blue: 36/255, alpha: 1)

    let attribution = UILabel()
    attribution.text = "Ad"
    attribution.textColor = UIColor(red: 245/255, green: 217/255, blue: 139/255, alpha: 1)
    attribution.font = .systemFont(ofSize: 11, weight: .semibold)

    let headline = UILabel()
    headline.text = nativeAd.headline
    headline.textColor = .white
    headline.font = .systemFont(ofSize: 17, weight: .semibold)
    headline.numberOfLines = 2

    let body = UILabel()
    body.text = nativeAd.body
    body.textColor = UIColor(red: 169/255, green: 160/255, blue: 188/255, alpha: 1)
    body.font = .systemFont(ofSize: 12)
    body.numberOfLines = 2
    body.isHidden = nativeAd.body == nil

    let callToAction = UIButton(type: .system)
    callToAction.setTitle(nativeAd.callToAction, for: .normal)
    callToAction.isHidden = nativeAd.callToAction == nil
    callToAction.isUserInteractionEnabled = false

    let stack = UIStackView(arrangedSubviews: [attribution, headline, body, callToAction])
    stack.axis = .vertical
    stack.spacing = 4
    stack.translatesAutoresizingMaskIntoConstraints = false
    adView.addSubview(stack)
    NSLayoutConstraint.activate([
      stack.leadingAnchor.constraint(equalTo: adView.leadingAnchor, constant: 14),
      stack.trailingAnchor.constraint(equalTo: adView.trailingAnchor, constant: -14),
      stack.topAnchor.constraint(equalTo: adView.topAnchor, constant: 10),
      stack.bottomAnchor.constraint(lessThanOrEqualTo: adView.bottomAnchor, constant: -10)
    ])
    adView.headlineView = headline
    adView.bodyView = body
    adView.callToActionView = callToAction
    adView.nativeAd = nativeAd
    return adView
  }
}
