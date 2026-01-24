########### --- VPN & OpenVPN --- ###########
# Keep all OpenVPN classes (core + helpers)
-keep class net.openvpn.** { *; }
-keep class de.blinkt.openvpn.** { *; }
-keep class com.schwabe.openvpn.** { *; }
-keep class com.github.** { *; }
-keep class com.github.openvpn.** { *; }
-keep class com.carriez.flutter_hsv_picker.** { *; }

# Explicitly keep OpenVPNService and related services
-keep class de.blinkt.openvpn.core.OpenVPNService { *; }
-keep class * extends android.net.VpnService { *; }
-keep class * extends android.app.Service { *; }
-keep class * implements android.content.ServiceConnection

# Keep all methods used via JNI (native code)
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep attributes required for reflection (annotations, signatures)
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# Keep Flutter plugin classes
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.embedding.** { *; }


########### --- AdMob & Ads --- ###########
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.android.gms.ads.rewarded.** { *; }
-keep class com.google.android.gms.ads.interstitial.** { *; }
-keep class com.google.android.gms.ads.banner.** { *; }

# Keep ad callbacks so they don't get stripped
-keepclassmembers class * {
    public void onUserEarnedReward(...);
    public void onAdLoaded(...);
    public void onAdFailedToLoad(...);
    public void onAdShowedFullScreenContent(...);
    public void onAdDismissedFullScreenContent(...);
    public void onAdFailedToShowFullScreenContent(...);
}


########### --- Google Sign-in & Firebase --- ###########
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.android.gms.common.** { *; }
-keep class com.google.android.gms.tasks.** { *; }
-keep class com.google.android.gms.internal.** { *; }
-keep class com.google.android.gms.auth.api.signin.** { *; }

-keep class com.google.firebase.** { *; }

########### --- AndroidX Lifecycle (prevent stripping observers/viewmodels) --- ###########
-keep class androidx.lifecycle.** { *; }

########### --- Dontwarn for OpenVPN --- ###########
-dontwarn de.blinkt.openvpn.**


########### --- Play Billing --- ###########
-keep class com.android.billingclient.api.** { *; }


########### --- Flutter Plugins --- ###########
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.engine.plugins.** { *; }


########### --- Play Core / Dynamic Delivery --- ###########
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }
-keep class com.google.android.play.core.common.** { *; }
-keep class com.google.android.play.core.listener.** { *; }


########### --- Kotlin Metadata (Prevent Reflection Issues) --- ###########
-keep class kotlin.Metadata { *; }
-keepclassmembers class kotlin.Metadata { *; }
