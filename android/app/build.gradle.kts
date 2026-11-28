import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing — real values live in android/key.properties
// (gitignored, never committed). Falls back to null/absent gracefully
// so a clean checkout without that file still configures (just can't
// produce a signed release build until it's created).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

android {
    namespace = "com.kingdomplatform.kingdom_platform"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.kingdomplatform.kingdom_platform"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Two installable apps from one codebase: the member-facing app
    // (unchanged applicationId/behavior) and a separate admin app,
    // distinguished only by applicationIdSuffix + app_name (per-flavor
    // res/values/strings.xml) — same launcher icon for both, since no
    // second logo variant exists. Which Dart entry point each flavor
    // runs is decided by the `-t` flag passed to `flutter build`/`run`,
    // not by anything in this file.
    flavorDimensions += "app"
    productFlavors {
        create("member") {
            dimension = "app"
        }
        create("admin") {
            dimension = "app"
            applicationIdSuffix = ".admin"
        }
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Falls back to the debug key only if key.properties is
            // genuinely missing (a fresh checkout before the keystore
            // has been set up) -- once it exists, every release build
            // is properly signed.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // R8 code shrinking + obfuscation. `proguard-android-optimize.txt`
            // (not the plain `proguard-android.txt`) so R8 actually runs its
            // optimization passes, not just shrinking. Resource shrinking
            // requires minification to be on (AGP hard constraint) -- see
            // proguard-rules.pro for the keep rules this needs against our
            // native/reflection-sensitive plugins (Agora, Play Billing, etc).
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

flutter {
    source = "../.."
}
