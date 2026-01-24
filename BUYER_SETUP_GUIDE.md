# 🚀 GEG VPN - Quick Setup Guide for Buyers

## ⚡ 3-Step Installation

### Step 1: Install Flutter Dependencies
```bash
flutter pub get
```

### Step 2: Run the App
```bash
flutter run
```

### Step 3: Build Release APK
```bash
flutter build apk --release
```

**That's it! Your VPN app is ready! 🎉**

---

## 📋 What You Need Before Starting

1. **Flutter SDK** installed (https://flutter.dev/docs/get-started/install)
2. **Android Studio** with Android SDK
3. **Java JDK** 11 or higher

**Check if Flutter is installed:**
```bash
flutter doctor -v
```

---

## 🔧 Complete Setup (Optional)

For detailed setup including:
- ✅ Firebase Authentication
- ✅ Google Play Billing
- ✅ AdMob Integration
- ✅ VPN Server Configuration
- ✅ WireGuard Support

**Read:** `CLIENT_SETUP_INSTRUCTIONS.md`

---

## 📱 App Features

✨ **OpenVPN Protocol** (Pre-configured)
✨ **WireGuard Ready** (Setup guide included)
✨ **Multi-Server Support** (India, USA, Singapore)
✨ **Firebase Google Sign-In**
✨ **In-App Purchases** (Monthly, Yearly, Lifetime)
✨ **AdMob Ads** (Banner, Interstitial, Rewarded)
✨ **Premium UI/UX** with Dark Mode
✨ **Android 7.0 - Android 15+ Support**

---

## 🆘 Quick Troubleshooting

**Problem:** Build errors
```bash
flutter clean
flutter pub get
```

**Problem:** Gradle errors
```bash
cd android
./gradlew clean
cd ..
flutter build apk
```

**Problem:** VPN not connecting
- Check `.ovpn` files in `assets/configs/`
- Grant VPN permission when prompted
- Check internet connection

---

## 📞 Support

For detailed documentation, see:
- `CLIENT_SETUP_INSTRUCTIONS.md` - Complete setup guide
- `GOOGLE_PLAY_BILLING_SETUP.md` - Billing configuration
- `README_ADS.md` - AdMob setup

---

## ⚠️ Important Notes

1. **Replace AdMob IDs** with your own in `lib/ads/ads_service.dart`
2. **Add your Firebase config** (`google-services.json`)
3. **Configure VPN servers** in `assets/configs/`
4. **Update package name** if needed (currently: `com.gegvpn.app`)

---

## 🎯 Project Structure

```
gegvpnapp/
├── lib/              ← Main source code
├── assets/           ← Images, configs, animations
├── android/          ← Android native code
├── ios/              ← iOS native code
└── pubspec.yaml      ← Dependencies
```

---

**Enjoy your VPN app! 🚀**

For questions or support, contact the seller.
