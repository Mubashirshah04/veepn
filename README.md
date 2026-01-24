# 🔐 GEG VPN - Premium Flutter VPN App

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.9.2-02569B?logo=flutter)
![Android](https://img.shields.io/badge/Android-7.0%20to%2015%2B-3DDC84?logo=android)
![License](https://img.shields.io/badge/License-Commercial-success)
![Status](https://img.shields.io/badge/Status-Production%20Ready-brightgreen)

**A professional, feature-rich VPN application built with Flutter**

[Features](#-features) • [Quick Start](#-quick-start) • [Documentation](#-documentation) • [Screenshots](#-screenshots)

</div>

---

## ✨ Features

### 🔒 VPN Protocols
- ✅ **OpenVPN** - Fully configured and working
- ✅ **WireGuard** - Ready to implement (guide included)

### 🌍 Multi-Server Support
- 🇮🇳 India (Mumbai)
- 🇺🇸 United States (New York)
- 🇸🇬 Singapore
- ➕ Easy to add unlimited servers

### 🔐 Authentication
- 🔥 Firebase Authentication
- 📧 Google Sign-In
- 👤 Email/Password Login
- 🔄 Auto-login & Session Management

### 💳 Monetization
- 💰 **Google Play In-App Billing**
  - Monthly Subscription ($4.99/month)
  - Yearly Subscription ($29.99/year)
  - Lifetime Purchase ($99.99)
- 📢 **AdMob Integration**
  - Banner Ads (with fallback)
  - Interstitial Ads
  - Rewarded Ads
  - App Open Ads

### 🎨 Premium UI/UX
- 🌓 Dark & Light Mode
- 💎 Glassmorphism Design
- ✨ Smooth Animations
- 🎯 Intuitive Navigation
- 📱 Responsive Layout

### 🚀 Advanced Features
- ⚡ Instant Connect (1-tap)
- 🎯 Auto Server Selection (Best/Fastest/Random)
- ⏱️ Connection Timer
- 📊 Real-time Statistics
- 🔔 Connection Notifications
- 🛡️ Kill Switch
- 🔄 Auto-reconnect

### 📱 Platform Support
- ✅ Android 7.0 - Android 15+ (API 24-35+)
- ✅ Tablet Support
- ✅ Multi-language Ready

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (3.9.2 or higher)
- Android Studio
- Java JDK 11+

### Installation

1. **Install Dependencies**
```bash
flutter pub get
```

2. **Run the App**
```bash
flutter run
```

3. **Build Release APK**
```bash
flutter build apk --release
```

**Output:** `build/app/outputs/flutter-apk/app-release.apk`

---

## 📚 Documentation

| Document | Description |
|----------|-------------|
| **BUYER_SETUP_GUIDE.md** | Quick 3-step setup for buyers |
| **CLIENT_SETUP_INSTRUCTIONS.md** | Complete setup guide (Firebase, Billing, AdMob, VPN) |
| **GOOGLE_PLAY_BILLING_SETUP.md** | In-app purchase configuration |
| **README_ADS.md** | AdMob integration details |

---

## 📁 Project Structure

```
gegvpnapp/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/                      # Data models
│   │   ├── server_model.dart
│   │   └── plan_model.dart
│   ├── screens/                     # UI screens
│   │   ├── home_screen.dart
│   │   ├── login_screen.dart
│   │   ├── servers_screen.dart
│   │   ├── plan_screen.dart
│   │   └── settings_screen.dart
│   ├── services/                    # Business logic
│   │   ├── openvpn_service.dart
│   │   ├── auth_service.dart
│   │   ├── billing_service.dart
│   │   └── subscription_service.dart
│   ├── widgets/                     # Reusable widgets
│   └── ads/                         # AdMob integration
├── assets/
│   ├── configs/                     # VPN configuration files
│   ├── flags/                       # Country flags
│   ├── icons/                       # App icons
│   └── animations/                  # Lottie animations
├── android/                         # Android native code
└── pubspec.yaml                     # Dependencies
```

---

## 🔧 Configuration

### 1. Firebase Setup
1. Create Firebase project
2. Add `google-services.json` to `android/app/`
3. Enable Google Authentication

### 2. AdMob Setup
1. Create AdMob account
2. Create ad units
3. Update ad IDs in `lib/ads/ads_service.dart`

### 3. VPN Servers
1. Add `.ovpn` files to `assets/configs/`
2. Update server list in `lib/screens/servers_screen.dart`

**See `CLIENT_SETUP_INSTRUCTIONS.md` for detailed steps**

---

## 🛠️ Tech Stack

| Technology | Purpose |
|------------|---------|
| **Flutter 3.9.2** | Cross-platform framework |
| **Firebase** | Authentication & Analytics |
| **OpenVPN Flutter** | VPN connectivity |
| **Google Mobile Ads** | Monetization |
| **In-App Purchase** | Subscriptions |
| **Provider** | State management |
| **Lottie** | Animations |

---

## 📱 Screenshots

### Home Screen
- Premium glassmorphism design
- One-tap connect button
- Server selection
- Connection timer

### Servers Screen
- Multi-server list
- Ping & load statistics
- Protocol badges
- Auto-selection options

### Plans Screen
- Subscription options
- In-app purchase integration
- Premium features list

### Settings Screen
- Dark/Light mode toggle
- Account management
- Help & Support
- Privacy policy

---

## 🔐 Security Features

- ✅ AES-256 Encryption
- ✅ DNS Leak Protection
- ✅ Kill Switch
- ✅ No Logs Policy
- ✅ Secure Authentication
- ✅ Auto-reconnect

---

## 📊 Performance

- ⚡ Instant connection (< 3 seconds)
- 🚀 Optimized battery usage
- 💾 Minimal data overhead
- 📱 Smooth 60 FPS UI
- 🔄 Efficient state management

---

## 🎯 Monetization Strategy

### Free Users
- ✅ Limited server access
- ✅ Ad-supported (Banner + Interstitial)
- ✅ Rewarded ads for free connection

### Premium Users
- ✅ All servers unlocked
- ✅ Ad-free experience
- ✅ Priority support
- ✅ Faster speeds

---

## 🚀 Deployment

### Google Play Store

1. **Build App Bundle**
```bash
flutter build appbundle --release
```

2. **Upload to Play Console**
- Internal Testing → Production
- Complete store listing
- Add screenshots
- Set pricing

3. **Configure In-App Products**
- Create subscription products
- Set pricing
- Enable billing

**See `CLIENT_SETUP_INSTRUCTIONS.md` for complete deployment guide**

---

## 🐛 Troubleshooting

### Build Issues
```bash
flutter clean
flutter pub get
flutter build apk
```

### VPN Connection Issues
- Check `.ovpn` file validity
- Grant VPN permission
- Verify internet connection
- Check server status

### Billing Issues
- Verify product IDs match
- Use test account for testing
- Wait 24-48 hours after product creation

---

## 📄 License

This is a **commercial product**. 

**Allowed:**
- ✅ Use in unlimited personal/client projects
- ✅ Modify source code
- ✅ Rebrand and resell as your own app

**Not Allowed:**
- ❌ Resell source code as-is
- ❌ Share/distribute source code
- ❌ Use in open-source projects

---

## 🆘 Support

For support and questions:

1. **Read Documentation** - Check all `.md` files
2. **Check Troubleshooting** - Common issues covered
3. **Contact Seller** - For technical support

---

## 🎉 What's Included

✅ Complete Flutter source code
✅ Android project files
✅ iOS project files (ready to configure)
✅ Assets (icons, flags, animations)
✅ Sample VPN configurations
✅ Firebase integration
✅ AdMob integration
✅ In-app billing setup
✅ Complete documentation
✅ Setup scripts
✅ Free lifetime updates

---

## 🔄 Version History

### Version 1.0.36 (Current)
- ✅ OpenVPN fully working
- ✅ Multi-server support
- ✅ Firebase authentication
- ✅ Google Play billing
- ✅ AdMob integration
- ✅ Premium UI/UX
- ✅ Dark mode support
- ✅ Android 7.0 - 15+ support

---

## 🌟 Why Choose GEG VPN?

✨ **Production Ready** - Launch immediately
✨ **Well Documented** - Complete setup guides
✨ **Clean Code** - Easy to customize
✨ **Modern UI** - Premium design
✨ **Monetization Ready** - Ads + Subscriptions
✨ **Scalable** - Add unlimited servers
✨ **Secure** - Industry-standard encryption
✨ **Support** - Comprehensive documentation

---

<div align="center">

**Made with ❤️ using Flutter**

⭐ **Rate this project** if you find it useful!

[Documentation](#-documentation) • [Support](#-support) • [License](#-license)

</div>
