pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // Bumped from 8.11.1 to unlock R8-integrated ("optimised") resource
    // shrinking, gated behind AGP 8.12+ -- deliberately staying on the
    // 8.x line rather than AGP 9 (Play Console's literal "9.0+"
    // suggestion), since 9.x requires Gradle 9.1+ and has open, active
    // Flutter Gradle plugin compatibility issues as of this Flutter
    // version. Pinned at 8.12 rather than 8.13+ -- 8.13 added a
    // stricter AAR-metadata compileSdk check that hard-fails against
    // agora_rtc_engine's bundled iris_method_channel module (compiled
    // against an old SDK level inside the package itself, outside our
    // control). 8.12 needs Gradle 8.13+, already satisfied by our 8.14
    // wrapper -- no Gradle bump needed.
    id("com.android.application") version "8.12.0" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
}

include(":app")
