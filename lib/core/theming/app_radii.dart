import 'package:flutter/material.dart';

/// Corner-radius tokens, per design-handoff/tokens.json §radius.
///
/// `sm`/`md`/`xl`/`pill` are kept from the prior token set for widgets not
/// yet migrated to the named spec tokens below (`hero`/`card`/`cardSm`/
/// `input`/`button`/`chip`/`thumb`) — both sets coexist during the
/// restyle; the named ones are what new/restyled widgets should use.
abstract final class AppRadii {
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 18; // == card, kept for widgets not yet migrated
  static const double xl = 20; // == chip
  static const double pill = 999;

  static const double hero = 22;
  static const double card = 18;
  static const double cardSm = 16;
  static const double input = 14;
  static const double button = 16;
  static const double chip = 20;
  static const double thumb = 12;

  static const BorderRadius smRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgRadius = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlRadius = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );

  static const BorderRadius heroRadius = BorderRadius.all(
    Radius.circular(hero),
  );
  static const BorderRadius cardRadius = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius cardSmRadius = BorderRadius.all(
    Radius.circular(cardSm),
  );
  static const BorderRadius inputRadius = BorderRadius.all(
    Radius.circular(input),
  );
  static const BorderRadius buttonRadius = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius chipRadius = BorderRadius.all(
    Radius.circular(chip),
  );
  static const BorderRadius thumbRadius = BorderRadius.all(
    Radius.circular(thumb),
  );
}
