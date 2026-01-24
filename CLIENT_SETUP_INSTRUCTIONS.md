# GEG VPN App - Complete Setup Instructions

## 📱 App Overview

**GEG VPN** is a premium Flutter-based VPN application with the following features:

### ✨ Key Features
- ✅ **OpenVPN Protocol Support** (Currently Active)
- ✅ **WireGuard Protocol Support** (Ready to Configure)
- ✅ **Multi-Server Support** (India, USA, Singapore)
- ✅ **Firebase Authentication** (Google Sign-In)
- ✅ **Google Play In-App Billing** (Monthly, Yearly, Lifetime Plans)
- ✅ **AdMob Integration** (Banner, Interstitial, Rewarded Ads)
- ✅ **Premium UI/UX** with Dark/Light Mode
- ✅ **Connection Timer & Statistics**
- ✅ **Auto Server Selection** (Best, Fastest, Random)
- ✅ **Android 7.0 - Android 15+ Support** (API 24-35+)

---

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Project Structure](#project-structure)
3. [Initial Setup](#initial-setup)
4. [VPN Configuration](#vpn-configuration)
   - [OpenVPN Setup](#openvpn-setup)
   - [WireGuard Setup](#wireguard-setup)
5. [Firebase Setup](#firebase-setup)
6. [Google Play Billing Setup](#google-play-billing-setup)
7. [AdMob Setup](#admob-setup)
8. [Building the App](#building-the-app)
9. [Testing](#testing)
10. [Deployment](#deployment)
11. [Troubleshooting](#troubleshooting)

---

## 🔧 Prerequisites

### Required Software
1. **Flutter SDK** (Latest stable version)
   - Download: https://flutter.dev/docs/get-started/install
   - Verify: `flutter --version`

2. **Android Studio** (Latest version)
   - Download: https://developer.android.com/studio
   - Install Android SDK (API 24-35)

3. **Java Development Kit (JDK)** 11 or higher
   - Download: https://www.oracle.com/java/technologies/downloads/

4. **Git** (For version control)
   - Download: https://git-scm.com/downloads

### Required Accounts
1. **Google Play Console Account** ($25 one-time fee)
2. **Firebase Account** (Free)
3. **AdMob Account** (Free)
4. **VPN Server Provider** (For OpenVPN/WireGuard configs)

---

## 📁 Project Structure

```
gegvpnapp/
├── android/                    # Android native code
│   ├── app/
│   │   ├── src/main/
│   │   │   ├── AndroidManifest.xml
│   │   │   └── res/
│   │   └── build.gradle
│   └── build.gradle
├── assets/                     # App assets
│   ├── configs/               # VPN configuration files
│   │   ├── mumbaai.ovpn       # India OpenVPN config
│   │   ├── singapore.ovpn     # Singapore OpenVPN config
│   │   └── unitedstates.ovpn  # USA OpenVPN config
│   ├── flags/                 # Country flags
│   │   ├── india.png
│   │   ├── singapore.png
│   │   └── usa.png
│   ├── icons/                 # App icons
│   │   ├── vpn.png
│   │   └── premium.png
│   └── animations/            # Lottie animations
├── lib/                       # Flutter source code
│   ├── main.dart             # App entry point
│   ├── models/               # Data models
│   │   ├── server_model.dart
│   │   └── plan_model.dart
│   ├── screens/              # UI screens
│   │   ├── home_screen.dart
│   │   ├── login_screen.dart
│   │   ├── servers_screen.dart
│   │   ├── plan_screen.dart
│   │   └── settings_screen.dart
│   ├── services/             # Business logic
│   │   ├── openvpn_service.dart
│   │   ├── auth_service.dart
│   │   ├── billing_service.dart
│   │   ├── subscription_service.dart
│   │   └── theme_service.dart
│   ├── widgets/              # Reusable widgets
│   │   ├── connect_button.dart
│   │   ├── server_tile.dart
│   │   └── premium_banner.dart
│   └── ads/                  # AdMob integration
│       └── ads_service.dart
├── pubspec.yaml              # Dependencies
├── README.md
├── GOOGLE_PLAY_BILLING_SETUP.md
└── README_ADS.md
```

---

## 🚀 Initial Setup

### Step 1: Clone/Download the Project
```bash
cd d:\gegvpnsourcefile\gegvpnapp
```

### Step 2: Install Flutter Dependencies
```bash
flutter pub get
```

### Step 3: Check Flutter Doctor
```bash
flutter doctor -v
```
Fix any issues reported by Flutter Doctor.

### Step 4: Clean Build
```bash
flutter clean
flutter pub get
```

---

## 🔐 VPN Configuration

### OpenVPN Setup

#### Current Status
✅ **OpenVPN is already configured and working**

The app currently supports 3 OpenVPN servers:
1. **India (Mumbai)** - `assets/configs/mumbaai.ovpn`
2. **Singapore** - `assets/configs/singapore.ovpn`
3. **United States** - `assets/configs/unitedstates.ovpn`

#### How to Add More OpenVPN Servers

**Step 1: Get OpenVPN Configuration Files**
- Purchase VPN server from providers like:
  - DigitalOcean
  - AWS EC2
  - Linode
  - Vultr
  - Or use OpenVPN Access Server

**Step 2: Add .ovpn Files**
1. Place your `.ovpn` file in `assets/configs/`
2. Example: `assets/configs/germany.ovpn`

**Step 3: Add Server to Code**

Open `lib/screens/servers_screen.dart` and add your server:

```dart
final List<Server> servers = [
  // Existing servers...
  
  // Add new server
  const Server(
    id: 'germany',
    name: 'Germany',
    location: 'Frankfurt, Germany',
    flagAssetPath: 'assets/flags/germany.png',
    configAssetPath: 'assets/configs/germany.ovpn',
    pingMs: 45,
    loadPercent: 35,
    protocol: 'OpenVPN',
  ),
];
```

**Step 4: Add Flag Image**
1. Download Germany flag image (PNG, 200x150px recommended)
2. Save to `assets/flags/germany.png`

**Step 5: Update pubspec.yaml**
```yaml
flutter:
  assets:
    - assets/flags/germany.png
    - assets/configs/germany.ovpn
```

**Step 6: Test**
```bash
flutter run
```

---

### WireGuard Setup

#### Current Status
⚠️ **WireGuard is NOT currently implemented** (Only OpenVPN is active)

#### How to Add WireGuard Support

**Step 1: Add WireGuard Package**

Update `pubspec.yaml`:
```yaml
dependencies:
  wireguard_flutter: ^1.0.0  # Add this
```

**Step 2: Create WireGuard Service**

Create `lib/services/wireguard_service.dart`:

```dart
import 'package:flutter/foundation.dart';
import 'package:wireguard_flutter/wireguard_flutter.dart';
import '../models/server_model.dart';

class WireGuardService extends ChangeNotifier {
  final WireGuard _wireGuard = WireGuard();
  
  String _status = 'DISCONNECTED';
  Server? _selectedServer;
  
  String get status => _status;
  Server? get selectedServer => _selectedServer;
  bool get isConnected => _status == 'CONNECTED';
  
  Future<void> connect(Server server) async {
    try {
      _status = 'CONNECTING';
      notifyListeners();
      
      // Load WireGuard config
      final config = await rootBundle.loadString(server.configAssetPath);
      
      // Connect to WireGuard
      await _wireGuard.connect(config);
      
      _status = 'CONNECTED';
      _selectedServer = server;
      notifyListeners();
    } catch (e) {
      _status = 'DISCONNECTED';
      notifyListeners();
      debugPrint('WireGuard connection error: $e');
    }
  }
  
  Future<void> disconnect() async {
    try {
      await _wireGuard.disconnect();
      _status = 'DISCONNECTED';
      notifyListeners();
    } catch (e) {
      debugPrint('WireGuard disconnect error: $e');
    }
  }
}
```

**Step 3: Add WireGuard Configuration Files**

1. Get WireGuard config from your VPN provider
2. Save as `assets/configs/server_name.conf`
3. Example config format:

```conf
[Interface]
PrivateKey = YOUR_PRIVATE_KEY
Address = 10.0.0.2/24
DNS = 1.1.1.1

[Peer]
PublicKey = SERVER_PUBLIC_KEY
Endpoint = server.example.com:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
```

**Step 4: Update Server Model**

Modify `lib/models/server_model.dart`:

```dart
class Server {
  final String id;
  final String name;
  final String location;
  final String flagAssetPath;
  final String configAssetPath;
  final int pingMs;
  final int loadPercent;
  final String protocol; // "OpenVPN" or "WireGuard"

  const Server({
    required this.id,
    required this.name,
    required this.location,
    required this.flagAssetPath,
    required this.configAssetPath,
    required this.pingMs,
    required this.loadPercent,
    required this.protocol,
  });
}
```

**Step 5: Add WireGuard Servers**

```dart
const Server(
  id: 'usa_wg',
  name: 'USA (WireGuard)',
  location: 'New York, USA',
  flagAssetPath: 'assets/flags/usa.png',
  configAssetPath: 'assets/configs/usa.conf',
  pingMs: 25,
  loadPercent: 40,
  protocol: 'WireGuard',
),
```

**Step 6: Update Connection Logic**

In your connect button, check protocol:

```dart
onPressed: () {
  if (server.protocol == 'OpenVPN') {
    openVpnService.connect();
  } else if (server.protocol == 'WireGuard') {
    wireGuardService.connect(server);
  }
}
```

---

## 🔥 Firebase Setup

### Step 1: Create Firebase Project

1. Go to https://console.firebase.google.com/
2. Click "Add Project"
3. Enter project name: "GEG VPN"
4. Enable Google Analytics (Optional)
5. Click "Create Project"

### Step 2: Add Android App to Firebase

1. In Firebase Console, click "Add App" → Android
2. Enter package name: `com.gegvpn.app`
3. Enter app nickname: "GEG VPN Android"
4. Download `google-services.json`
5. Place file in: `android/app/google-services.json`

### Step 3: Enable Authentication

1. In Firebase Console → Authentication
2. Click "Get Started"
3. Enable "Google" sign-in provider
4. Enter support email
5. Click "Save"

### Step 4: Get SHA-1 Certificate

```bash
cd android
./gradlew signingReport
```

Copy the SHA-1 fingerprint and add it to Firebase:
1. Firebase Console → Project Settings
2. Under "Your apps" → Android app
3. Click "Add fingerprint"
4. Paste SHA-1

### Step 5: Verify Firebase Configuration

The app already has Firebase dependencies in `pubspec.yaml`:
```yaml
dependencies:
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  google_sign_in: ^6.2.1
```

---

## 💳 Google Play Billing Setup

### Step 1: Create Google Play Console Account

1. Go to https://play.google.com/console
2. Pay $25 one-time registration fee
3. Complete account setup

### Step 2: Create App in Play Console

1. Click "Create App"
2. App name: "GEG VPN"
3. Default language: English
4. App type: App
5. Free or Paid: Free (with in-app purchases)

### Step 3: Create Subscription Products

Go to **Monetize → Products → Subscriptions**

**Product 1: Monthly Subscription**
- Product ID: `geg_vpn_monthly`
- Name: GEG VPN Monthly
- Description: Monthly VPN subscription with unlimited access
- Price: $4.99/month
- Billing period: 1 month
- Free trial: 7 days (optional)

**Product 2: Yearly Subscription**
- Product ID: `geg_vpn_yearly`
- Name: GEG VPN Yearly
- Description: Yearly VPN subscription with 50% savings
- Price: $29.99/year
- Billing period: 1 year
- Free trial: 7 days (optional)

**Product 3: Lifetime Purchase**
- Go to **Monetize → Products → In-app products**
- Product ID: `geg_vpn_lifetime`
- Name: GEG VPN Lifetime
- Description: One-time lifetime purchase
- Price: $99.99
- Type: Managed product (one-time purchase)

### Step 4: Configure License Testing

1. Go to **Setup → License testing**
2. Add test email addresses
3. Set response to "RESPOND_NORMALLY"

### Step 5: Link to Firebase (Optional)

For server-side purchase verification:
1. Firebase Console → Project Settings → Service Accounts
2. Generate new private key
3. Upload to Google Play Console → Monetization setup

**Note:** The app already has billing code configured in `lib/services/billing_service.dart`

---

## 📢 AdMob Setup

### Step 1: Create AdMob Account

1. Go to https://admob.google.com/
2. Sign in with Google account
3. Complete account setup

### Step 2: Create App in AdMob

1. Click "Apps" → "Add App"
2. Select "Android"
3. App name: "GEG VPN"
4. Link to Google Play: No (if not published yet)
5. Note down the **App ID**

### Step 3: Create Ad Units

**Banner Ad Unit (Primary)**
1. Click "Ad units" → "Add ad unit"
2. Select "Banner"
3. Ad unit name: "GEG VPN Banner Primary"
4. Note down the **Ad Unit ID**

**Banner Ad Unit (Secondary - Fallback)**
1. Create another banner ad unit
2. Ad unit name: "GEG VPN Banner Secondary"

**Interstitial Ad Unit (Primary)**
1. Select "Interstitial"
2. Ad unit name: "GEG VPN Interstitial Primary"

**Interstitial Ad Unit (Secondary)**
1. Create another interstitial ad unit
2. Ad unit name: "GEG VPN Interstitial Secondary"

**Rewarded Ad Unit (Primary)**
1. Select "Rewarded"
2. Ad unit name: "GEG VPN Rewarded Primary"

**Rewarded Ad Unit (Secondary)**
1. Create another rewarded ad unit
2. Ad unit name: "GEG VPN Rewarded Secondary"

**App Open Ad Unit**
1. Select "App open"
2. Ad unit name: "GEG VPN App Open"

### Step 4: Update Ad IDs in Code

Open `lib/ads/ads_service.dart` and replace with your Ad IDs:

```dart
// Replace these with your actual AdMob IDs
static const String _appId = 'YOUR_ADMOB_APP_ID';
static const String _bannerPrimaryId = 'YOUR_BANNER_PRIMARY_ID';
static const String _bannerSecondaryId = 'YOUR_BANNER_SECONDARY_ID';
static const String _interstitialPrimaryId = 'YOUR_INTERSTITIAL_PRIMARY_ID';
static const String _interstitialSecondaryId = 'YOUR_INTERSTITIAL_SECONDARY_ID';
static const String _rewardedPrimaryId = 'YOUR_REWARDED_PRIMARY_ID';
static const String _rewardedSecondaryId = 'YOUR_REWARDED_SECONDARY_ID';
static const String _appOpenId = 'YOUR_APP_OPEN_ID';
```

### Step 5: Update AndroidManifest.xml

Open `android/app/src/main/AndroidManifest.xml` and update:

```xml
<!-- AdMob App ID -->
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="YOUR_ADMOB_APP_ID" />
```

### Step 6: Test Ads

For testing, use Google's test ad units (already configured):
- Test Banner: `ca-app-pub-3940256099942544/6300978111`
- Test Interstitial: `ca-app-pub-3940256099942544/1033173712`
- Test Rewarded: `ca-app-pub-3940256099942544/5224354917`

**Important:** Always use test ads during development to avoid account suspension!

---

## 🏗️ Building the App

### Debug Build (For Testing)

```bash
flutter run
```

### Release APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Release App Bundle (For Google Play)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### Signed Release Build

**Step 1: Create Keystore**

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Enter details:
- Password: (Choose a strong password)
- Name: Your name
- Organization: Your company
- City, State, Country

**Step 2: Configure Signing**

Create `android/key.properties`:

```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=../upload-keystore.jks
```

**Step 3: Update build.gradle**

The signing configuration is already set up in `android/app/build.gradle`

**Step 4: Build Signed APK/AAB**

```bash
flutter build appbundle --release
```

---

## 🧪 Testing

### Test on Physical Device

1. Enable Developer Options on Android device
2. Enable USB Debugging
3. Connect device via USB
4. Run: `flutter devices`
5. Run: `flutter run`

### Test VPN Connection

1. Open app
2. Select a server
3. Tap "Connect" button
4. Grant VPN permission when prompted
5. Verify connection status
6. Check IP address change: https://whatismyipaddress.com/

### Test In-App Purchases

1. Add test account in Google Play Console
2. Install app via Internal Testing track
3. Sign in with test account
4. Try purchasing subscriptions
5. Verify purchase restoration

### Test Ads

1. Use test ad units during development
2. Verify banner ads appear
3. Test interstitial ads (shown on disconnect)
4. Test rewarded ads (shown when connecting for free)

---

## 🚀 Deployment

### Step 1: Prepare for Release

1. Update version in `pubspec.yaml`:
```yaml
version: 1.0.0+1
```

2. Update app name and icon if needed

3. Test thoroughly on multiple devices

### Step 2: Create Internal Testing Release

1. Go to Google Play Console
2. Testing → Internal testing
3. Create new release
4. Upload AAB file
5. Add release notes
6. Review and rollout

### Step 3: Add Testers

1. Create email list of testers
2. Share testing link with them
3. Collect feedback

### Step 4: Production Release

1. Go to Production → Create new release
2. Upload AAB file
3. Complete store listing:
   - App name
   - Short description
   - Full description
   - Screenshots (at least 2)
   - Feature graphic
   - App icon
4. Content rating questionnaire
5. Pricing & distribution
6. Review and publish

### Step 5: Monitor

1. Check crash reports
2. Monitor reviews
3. Track billing reports
4. Monitor AdMob earnings

---

## 🔧 Troubleshooting

### Common Issues

#### 1. VPN Connection Fails

**Problem:** VPN doesn't connect

**Solutions:**
- Check `.ovpn` file is valid
- Verify server is online
- Check internet connection
- Grant VPN permission in Android settings
- Check logs: `flutter logs`

#### 2. Google Sign-In Fails

**Problem:** Google authentication doesn't work

**Solutions:**
- Verify `google-services.json` is in correct location
- Check SHA-1 certificate is added to Firebase
- Enable Google sign-in in Firebase Console
- Clear app data and try again

#### 3. In-App Purchases Not Working

**Problem:** Can't purchase subscriptions

**Solutions:**
- Verify product IDs match exactly
- Check products are active in Play Console
- Use test account for testing
- App must be uploaded to Play Console (Internal Testing minimum)
- Wait 24-48 hours after creating products

#### 4. Ads Not Showing

**Problem:** AdMob ads don't appear

**Solutions:**
- Use test ad units during development
- Verify AdMob app ID in AndroidManifest.xml
- Check ad units are active in AdMob
- Wait 24-48 hours for ad inventory to fill
- Check internet connection
- Review AdMob policy compliance

#### 5. Build Errors

**Problem:** App doesn't build

**Solutions:**
```bash
flutter clean
flutter pub get
flutter pub upgrade
flutter doctor -v
```

#### 6. Firebase Initialization Error

**Problem:** Firebase fails to initialize

**Solutions:**
- Verify `google-services.json` is correct
- Check package name matches: `com.gegvpn.app`
- Update Firebase dependencies
- Sync Gradle files

---

## 📞 Support & Resources

### Documentation
- Flutter: https://flutter.dev/docs
- Firebase: https://firebase.google.com/docs
- Google Play Billing: https://developer.android.com/google/play/billing
- AdMob: https://developers.google.com/admob

### Additional Files
- `GOOGLE_PLAY_BILLING_SETUP.md` - Detailed billing setup
- `README_ADS.md` - Detailed AdMob integration guide

### Contact Developer
For technical support or custom modifications, contact the development team.

---

## 📝 Important Notes

1. **Never click your own ads** - This violates AdMob policies and can get your account banned

2. **Test thoroughly** - Always test on multiple devices before releasing

3. **Keep credentials secure** - Never commit `key.properties` or keystore files to Git

4. **Update regularly** - Keep Flutter and dependencies up to date

5. **Monitor performance** - Use Firebase Analytics to track app usage

6. **Respect privacy** - Comply with GDPR and other privacy regulations

7. **VPN Server Maintenance** - Regularly check server uptime and performance

8. **Backup** - Always backup your keystore file securely

---

## ✅ Pre-Launch Checklist

- [ ] VPN servers are configured and working
- [ ] Firebase authentication is set up
- [ ] Google Play billing products are created
- [ ] AdMob ad units are configured
- [ ] App is tested on multiple devices
- [ ] All permissions are properly requested
- [ ] Privacy policy is created and linked
- [ ] Terms of service are created
- [ ] App icon and splash screen are finalized
- [ ] Store listing is complete
- [ ] Screenshots are prepared
- [ ] Keystore is backed up securely
- [ ] Version number is updated
- [ ] Release notes are written
- [ ] Internal testing is completed
- [ ] All bugs are fixed

---

## 🎉 Congratulations!

You now have a complete understanding of the GEG VPN app. Follow these instructions step by step, and you'll have a fully functional VPN app ready for the Google Play Store!

**Good luck with your launch! 🚀**
