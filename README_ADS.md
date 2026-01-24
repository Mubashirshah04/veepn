# AdMob Integration Guide

This document explains the AdMob integration in the GEG VPN Flutter app.

## Overview

The app uses Google Mobile Ads with fallback logic for all ad types:
- **Banner Ads**: Displayed at the bottom of screens
- **Interstitial Ads**: Shown when disconnecting VPN (non-premium users)
- **Rewarded Ads**: Shown when users choose "Watch Ad" to connect for free
- **App Open Ads**: Available for future use

## Ad Unit IDs

### Real Ad Units (Production)
- **App ID**: `ca-app-pub-1163652675041253~9687762021`
- **Banner Primary**: `ca-app-pub-1163652675041253/6801990028`
- **Banner Secondary**: `ca-app-pub-1163652675041253/7160852795`
- **Interstitial Primary**: `ca-app-pub-1163652675041253/6168987714`
- **Interstitial Secondary**: `ca-app-pub-1163652675041253/6478556393`
- **Rewarded Primary**: `ca-app-pub-1163652675041253/3351236779`
- **Rewarded Secondary**: `ca-app-pub-1163652675041253/1549663342`
- **App Open**: `ca-app-pub-1163652675041253/2897553971`

### Test Ad Units (Development)
- **Banner**: `ca-app-pub-3940256099942544/6300978111`
- **Interstitial**: `ca-app-pub-3940256099942544/1033173712`
- **Rewarded**: `ca-app-pub-3940256099942544/5224354917`
- **App Open**: `ca-app-pub-3940256099942544/3419835294`

## Configuration

### Debug Mode
- Uses real ad units with test device configuration
- Test device ID: `D29A4AE1587963DC25E3FD13A0FA0552`
- Shows warning: "USING REAL ADS IN DEBUG MODE — DO NOT CLICK YOUR OWN ADS."

### Release Mode
- Uses real ad units without test device configuration
- No test device restrictions

## Fallback Logic

Each ad type has primary and secondary ad units:
1. **Primary ad unit** is loaded first
2. If primary fails, **secondary ad unit** is automatically loaded
3. If both fail, retry with exponential backoff (5-30 seconds for banners, 10-60 seconds for full-screen ads)
4. After max retries, ads are retried after 10-20 minutes

## Testing

### Debug Mode Testing
```bash
flutter run
```
- Real ads will be shown with test device configuration
- Check console logs for ad loading status
- Look for `[AdMob]` prefixed messages

### Release APK Testing
```bash
flutter build apk --release
```
- Install the APK on a device
- Real ads will be shown (may take time to fill)
- Check logcat for ad events

### Ad Loading Status
Check console/logcat for these messages:
- `[AdMob] Banner Ad loaded successfully`
- `[AdMob] Interstitial Ad loaded successfully`
- `[AdMob] Rewarded Ad loaded successfully`
- `[AdMob] Ad failed to load` (with error details)

## Troubleshooting

### "No Fill" Errors
- **Code 3**: AdMob has no ads to serve
- **Solution**: Wait for AdMob to propagate ads (can take 24-48 hours)
- **Fallback**: Secondary ad units will be tried automatically

### Ads Not Showing
1. Check if AdMob is properly initialized
2. Verify App ID in `AndroidManifest.xml`
3. Ensure ad units are enabled in AdMob dashboard
4. Check network connectivity
5. Wait for AdMob propagation (new apps can take time)

### Test Device Setup
1. Run app in debug mode
2. Check logcat for your device ID
3. Add device ID to AdMob test devices list
4. Use test ad units for development

## File Structure

```
lib/
├── ads/
│   └── ads_service.dart          # Centralized ad management
├── widgets/
│   └── admob_banner.dart         # Banner ad widget (renamed to BottomBannerAd)
└── screens/
    ├── home_screen.dart          # Main screen with ad integration
    └── [other screens]           # All screens use BottomBannerAd
```

## Usage Examples

### Banner Ads
```dart
// Automatically displayed in screens
const BottomBannerAd()
```

### Interstitial Ads
```dart
final ads = Provider.of<AdsService>(context, listen: false);
ads.showInterstitialAd();
```

### Rewarded Ads
```dart
final ads = Provider.of<AdsService>(context, listen: false);
ads.showRewardedAd(() {
  // Callback when user earns reward
  print('Reward earned!');
});
```

## Important Notes

1. **Never click your own ads** - This violates AdMob policies
2. **Test with real ads** - Test ads don't reflect real performance
3. **Monitor ad performance** - Check AdMob dashboard regularly
4. **Respect user experience** - Don't show too many ads
5. **Handle failures gracefully** - App should work even if ads fail

## Support

For AdMob-specific issues:
1. Check [AdMob Help Center](https://support.google.com/admob/)
2. Review [Google Mobile Ads documentation](https://developers.google.com/admob/flutter)
3. Check app-ads.txt setup in AdMob dashboard

For app-specific issues:
1. Check console/logcat logs
2. Verify ad unit IDs are correct
3. Ensure proper initialization sequence
