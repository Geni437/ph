# R8 keep rules for release minification/shrinking (see build.gradle.kts).
#
# R8 only processes this module's Java/Kotlin bytecode -- Dart code is
# AOT-compiled separately and untouched, so packages like supabase_flutter,
# drift, riverpod and freezed need nothing here. Most official Flutter
# plugins (video_player, image_picker, permission_handler, path_provider,
# shared_preferences, connectivity_plus, ...) already ship their own
# consumer-rules.pro bundled in their .aar, which R8 merges in
# automatically. The rules below cover the native/reflection-sensitive
# surfaces that don't: Agora's RTC SDK (JNI), Google Play Billing
# (in_app_purchase), and Play Core (referenced by Flutter's own embedding
# for deferred-component support, even though this app doesn't use it).

# Flutter embedding itself.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.embedding.**

# Agora RTC Engine -- large native SDK, JNI-bridged; obfuscating/removing
# its Java-side classes breaks the native side's ability to find them.
-keep class io.agora.** { *; }
-dontwarn io.agora.**

# Google Play Billing (in_app_purchase / in_app_purchase_android).
-keep class com.android.billingclient.** { *; }
-dontwarn com.android.billingclient.**

# Play Core -- Flutter's embedding references split-install/deferred-
# component classes reflectively even when unused by the app itself.
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# JNI: keep any class with a native method so R8 never renames past what
# the native side is looking up by signature.
-keepclasseswithmembernames class * {
    native <methods>;
}

# Parcelable CREATOR fields -- required for platform-channel argument
# marshalling across several plugins.
-keepclassmembers class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

# Enum values()/valueOf() -- some plugins resolve these reflectively.
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

-keepattributes Signature, *Annotation*, Exceptions, InnerClasses
