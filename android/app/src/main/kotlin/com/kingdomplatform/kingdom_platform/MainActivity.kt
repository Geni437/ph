package com.kingdomplatform.kingdom_platform

import io.flutter.embedding.android.FlutterFragmentActivity

// flutter_stripe's PaymentSheet is backed by AndroidX Fragments, which
// require a FragmentActivity host — FlutterActivity alone isn't enough
// (this is flutter_stripe's documented Android setup requirement).
class MainActivity : FlutterFragmentActivity()
