import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'env_config.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  bool _initialized = false;
  bool get isInitialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;
    // Skip SDK init entirely when ads are disabled in env.json
    if (!EnvConfig().adsEnabled) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
    } catch (e) {
      debugPrint('Failed to initialize AdMob: $e');
    }
  }

  /// Returns the banner ad unit ID from env.json.
  /// Falls back to Google's test ID if env is not loaded yet.
  String get bannerAdUnitId {
    final id = EnvConfig().bannerAdUnitIdAndroid;
    if (id.isEmpty) {
      // Google's official test banner ID — safe for development
      return 'ca-app-pub-3940256099942544/6300978111';
    }
    return id;
  }

  /// Helper to create and load a standard banner ad
  BannerAd createBannerAd({
    required void Function(Ad ad) onAdLoaded,
    required void Function(Ad ad, LoadAdError error) onAdFailedToLoad,
  }) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: (ad, error) {
          onAdFailedToLoad(ad, error);
          ad.dispose();
        },
      ),
    );
  }
}
