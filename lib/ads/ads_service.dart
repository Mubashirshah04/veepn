// TEMPORARILY DISABLED - Will re-enable when google_mobile_ads package is added back
// Uncomment the import below when adding AdMob back:
// import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'dart:async';
import 'package:flutter/foundation.dart';

class AdsService extends ChangeNotifier {
  // Stub implementation - returns empty state
  // When AdMob is re-added, uncomment the original implementation below
  
  bool get isHomeBannerLoaded => false;
  bool get isPlanBannerLoaded => false;
  bool get isRewardedLoaded => false;
  bool get isInterstitialLoaded => false;
  bool get isHomeBannerLoading => false;
  bool get isPlanBannerLoading => false;
  bool get isRewardedLoading => false;
  bool get isInterstitialLoading => false;
  
  Map<String, bool> get adLoadingStatus => {
    'homeBanner': false,
    'planBanner': false,
    'rewarded': false,
    'interstitial': false,
  };
  
  // Stub getters
  dynamic get readyHomeBannerAd => null;
  dynamic get readyPlanBannerAd => null;
  dynamic get readyRewardedAd => null;
  
  // Stub methods - do nothing
  Future<void> initialize() async {
    debugPrint('[AdsService] Stub implementation - AdMob disabled');
  }
  
  void forceLoadHomeBanner() {
    debugPrint('[AdsService] Stub - forceLoadHomeBanner called');
  }
  
  void forceLoadPlanBanner() {
    debugPrint('[AdsService] Stub - forceLoadPlanBanner called');
  }
  
  void forceLoadRewardedAd() {
    debugPrint('[AdsService] Stub - forceLoadRewardedAd called');
  }
  
  void forceLoadInterstitialAd() {
    debugPrint('[AdsService] Stub - forceLoadInterstitialAd called');
  }
  
  Future<bool> showRewardedAd(VoidCallback onRewardEarned) async {
    debugPrint('[AdsService] Stub - showRewardedAd called');
    onRewardEarned(); // Call callback immediately for testing
    return true;
  }
  
  Future<bool> showInterstitialAd() async {
    debugPrint('[AdsService] Stub - showInterstitialAd called');
    return true;
  }
}

/*
ORIGINAL IMPLEMENTATION - Uncomment when adding google_mobile_ads back:

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdsService extends ChangeNotifier {
  // Test mode flag - automatically use test ads in debug, real ads in release
  static const bool _isTestMode = false; // Real ads for production 
  
  // Test Ad Unit IDs (always return test ads)
  static const String _testBannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testRewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';
  static const String _testInterstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712';
  
  // Real Ad Unit IDs
  static const String _realHomeBannerAdUnitId = 'ca-app-pub-1163652675041253/6801990028';
  static const String _realPlanBannerAdUnitId = 'ca-app-pub-1163652675041253/7160852795';
  static const String _realRewardedAdUnitId = 'ca-app-pub-1163652675041253/6168987714';
  static const String _realInterstitialAdUnitId = 'ca-app-pub-1163652675041253/6168987714';
  
  // ... rest of original implementation ...
}

*/
