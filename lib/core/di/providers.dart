/// Barrel export for core providers — a convenience for feature code that
/// needs several of them, not where any provider's logic lives (that stays
/// colocated with the thing it provides, e.g. `dio_client.dart`).
library;

export '../network/dio_client.dart';
export '../network/supabase_client_provider.dart';
export '../theming/theme_mode_provider.dart';
