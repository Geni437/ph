/// Spacing scale. Deliberately 4-based rather than 8-only, so tighter
/// "premium" micro-spacing (4/12/20) can sit alongside coarser macro
/// spacing (24/32/48) the way Airbnb/Notion-tier UIs do.
///
/// The named constants below map onto design-handoff/tokens.json §space
/// for the Prophet Lincoln Ministries redesign: `lg` already equals
/// `screenGutter` (16) and `sm` already equals `gapSm` (8) — `gapMd`,
/// `sectionGap`, `cardPadding` and `heroPadding` are new, spec-exact
/// values that don't fit the generic scale above.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
  static const double massive = 48;
  static const double giant = 64;

  static const double screenGutter = lg; // 16
  static const double gapSm = sm; // 8
  static const double gapMd = 10;
  static const double gapLg = 14;
  static const double cardPadding = 14;
  static const double heroPadding = 18;
  static const double sectionGap = 22;
  static const double topSafeArea = 54;
}
