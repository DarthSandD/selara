import java.util.Properties

// Standard Flutter template: read local.properties for the version that
// `flutter build` writes from pubspec.yaml.
val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localPropertiesFile.inputStream().use { localProperties.load(it) }
}

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.darrenlabs.selara"
    compileSdk = 36
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.darrenlabs.selara"
        minSdk = 24
        targetSdk = 34
        // Version comes from pubspec.yaml via local.properties (written by
        // `flutter build`). Fallbacks only; never hardcode the release version.
        versionCode = (localProperties.getProperty("flutter.versionCode")?.toIntOrNull() ?: 1)
        versionName = localProperties.getProperty("flutter.versionName") ?: "1.0"
    }

    signingConfigs {
        getByName("debug") {
            // Pinned sideload key: CI decodes DEBUG_KEYSTORE_B64 to
            // ~/.android/debug.keystore (or SELARA_KEYSTORE points at it).
            // Passwords come from env, defaulting to the standard debug
            // values. No key material is committed in this repo.
            val ksPath = System.getenv("SELARA_KEYSTORE")
                ?: "${System.getProperty("user.home")}/.android/debug.keystore"
            storeFile = file(ksPath)
            storePassword = System.getenv("SELARA_KEYSTORE_PASSWORD") ?: "android"
            keyAlias = System.getenv("SELARA_KEY_ALIAS") ?: "androiddebugkey"
            keyPassword = System.getenv("SELARA_KEY_PASSWORD") ?: "android"
        }
    }

    buildTypes {
        release {
            // Release APK is signed with the same pinned debug key so it
            // installs over the debug builds already on Darren's phone.
            // A Play Store submission would need a real upload key later.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            // App ProGuard rules (see proguard-rules.pro): the Flutter Gradle
            // plugin enables R8 for release builds; these keeps preserve the
            // Pigeon-JNI surface that R8 would otherwise rename and break
            // (shared_preferences_android 2.5.0, NoSuchMethodError on
            // SharedPreferencesApiRegistrar.getAll, 2026-10-18).
            proguardFiles("proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {

}
