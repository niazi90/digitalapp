import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  // Test Ad Unit IDs (Replace with your actual Ad Unit IDs)
  static const String appId = 'ca-app-pub-3940256099942544~3347511713';
  static const String bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const String interstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712';
  static const String rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';

  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      
      // ignore: avoid_print
      print('Ads initialized successfully');
    } catch (e) {
      print('Failed to initialize ads: $e');
      _isInitialized = false;
    }
  }

  static void updateTestDevices(List<String> testDeviceIds) {
    MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        testDeviceIds: testDeviceIds,
      ),
    );
  }

  static BannerAd createBannerAd({
    required AdSize size,
    required AdRequest request,
    required BannerAdListener listener,
  }) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: size,
      request: request,
      listener: listener,
    );
  }

  static Future<void> loadInterstitialAd({
    required InterstitialAdLoadCallback adLoadCallback,
    AdRequest? request,
  }) async {
    return InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: request ?? AdRequest(),
      adLoadCallback: adLoadCallback,
    );
  }

  static Future<void> loadRewardedAd({
    required RewardedAdLoadCallback adLoadCallback,
    AdRequest? request,
  }) async {
    return RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: request ?? AdRequest(),
      rewardedAdLoadCallback: adLoadCallback,
    );
  }

  static AdRequest createAdRequest({
    List<String>? keywords,
    String? contentUrl,
    bool nonPersonalizedAds = false,
  }) {
    return AdRequest(
      keywords: keywords,
      contentUrl: contentUrl,
      nonPersonalizedAds: nonPersonalizedAds,
    );
  }
}