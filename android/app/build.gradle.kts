import java.util.Properties
import java.io.FileInputStream
import java.io.File

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Load keystore properties
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.gegvpn.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_1_8.toString()
    }

    defaultConfig {
        applicationId = "com.gegvpn.app"
        minSdk = 24  // Android 7.0 (Nougat) - Minimum supported version
        targetSdk = flutter.targetSdkVersion  // Latest Android version (Android 15+)
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // ✅ MultiDex enable kiya to fix ClassNotFoundException crash
        // Required for all Android versions to support large app size
        multiDexEnabled = true
        
        // ✅ NDK configuration for VPN native libraries
        // Universal ABI support for all Android devices (7-15)
        ndk {
            abiFilters += listOf("armeabi-v7a", "arm64-v8a", "x86", "x86_64")
        }
        
        // ✅ Universal compatibility note:
        // - minSdk 24 = Android 7.0 (Nougat) - 2016
        // - Supports: Android 7, 8, 9, 10, 11, 12, 13, 14, 15+
        // - VPN instant connection optimized for all versions
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            // 🔧 TEMPORARILY DISABLED minify to fix VPN first-time connection issue
            isMinifyEnabled = false
            isShrinkResources = false
            isDebuggable = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
    
    // ✅ Packaging options for native libraries
    packagingOptions {
        jniLibs {
            useLegacyPackaging = true
        }
    }
}

// Fix for build issues
tasks.register("cleanLockedFiles") {
    doLast {
        logger.lifecycle("Cleaning potentially locked files")
        // Delete CMake temporary files that might be locked
        val cxxDir = file("${project.buildDir}/.cxx")
        if (cxxDir.exists()) {
            logger.lifecycle("Deleting locked CMake files: $cxxDir")
            try {
                cxxDir.deleteRecursively()
                logger.lifecycle("Successfully deleted CMake directory")
            } catch (e: Exception) {
                logger.lifecycle("Could not delete directory: $e - Will continue anyway")
            }
        }
    }
}

tasks.named("preBuild") {
    dependsOn("cleanLockedFiles")
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.core:core-ktx:1.10.1")
    implementation("androidx.appcompat:appcompat:1.6.1")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.6.4")
    implementation(platform("com.google.firebase:firebase-bom:34.2.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.android.billingclient:billing:6.1.0")
    implementation("com.google.android.gms:play-services-ads:22.6.0")

    // ✅ MultiDex library added
    implementation("androidx.multidex:multidex:2.0.1")
}
repositories {
    mavenCentral()
    google()
    maven { url = uri("https://jitpack.io") }
}

