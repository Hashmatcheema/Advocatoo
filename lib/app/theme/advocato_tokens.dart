import 'package:flutter/material.dart';

import '../../utils/constants.dart';

export 'advocato_motion.dart';

/// Design tokens for Advocato.
///
/// This is the single home for spacing, elevation, icon sizing and semantic
/// status colours. Colours, radius and the brand palette continue to live in
/// `utils/constants.dart` ([AdvocatoColors], [AdvocatoRadius]); they are
/// re-exported conceptually here so screens can import one place.
///
/// Direction: deep navy/ink primary, muted gold/brass accent, warm paper
/// surfaces — serious, calm, legal. No playful colour except semantic status.

/// 4-pt spacing scale. Replaces scattered `SizedBox(height: 6/10/14)` magic
/// numbers with named, consistent steps.
class AdvocatoSpacing {
  AdvocatoSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Default screen edge padding.
  static const EdgeInsets screen = EdgeInsets.all(lg);

  /// Default inset for card content.
  static const EdgeInsets card = EdgeInsets.all(14);
}

/// Soft, premium elevation. Apple-style: subtle shadow, never heavy.
class AdvocatoElevation {
  AdvocatoElevation._();

  static List<BoxShadow> resting(ColorScheme cs) => [
    BoxShadow(
      color: cs.shadow.withValues(alpha: 0.05),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> raised(ColorScheme cs) => [
    BoxShadow(
      color: cs.shadow.withValues(alpha: 0.10),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}

/// Consistent icon sizing.
class AdvocatoIconSize {
  AdvocatoIconSize._();

  static const double xs = 13;
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 48;
}

/// Semantic status + urgency colours.
///
/// Urgency drives the colour of "next hearing" chips: the closer the date,
/// the hotter the colour (blue → amber → red). This is the one place playful
/// colour is allowed, because it carries meaning.
class AdvocatoStatus {
  AdvocatoStatus._();

  static const Color active = AdvocatoColors.success; // 0xFF3D7A4A
  static const Color closed = Color(0xFF7F7D79);

  static const Color today = Color(0xFFB3261E); // urgent red
  static const Color soon = AdvocatoColors.accent; // gold/amber — within a week
  static const Color upcoming = Color(0xFF2C5A8C); // calm blue — later
  static const Color none = Color(0xFF7F7D79); // no upcoming hearing

  /// Map "days until next hearing" to an urgency colour.
  /// [days] is null when there is no upcoming hearing.
  static Color urgencyFor(int? days) {
    if (days == null) return none;
    if (days <= 0) return today;
    if (days <= 7) return soon;
    return upcoming;
  }
}
