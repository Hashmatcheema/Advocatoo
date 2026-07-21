import 'package:flutter/animation.dart';

/// Centralised motion language for Advocato.
///
/// One set of durations and curves used across the app so transitions feel
/// consistent and intentional — calm, premium, never bouncy.
///
/// Existing screens may still reference [AdvocatoAnimations] in
/// `utils/constants.dart`; both are kept in sync intentionally. New code should
/// prefer [AdvocatoMotion].
class AdvocatoMotion {
  AdvocatoMotion._();

  // ── Durations ──────────────────────────────────────────────────────────────
  /// Press feedback, toggles, tiny state flips.
  static const Duration fast = Duration(milliseconds: 160);

  /// Chips, small reveals, list-item entrances.
  static const Duration medium = Duration(milliseconds: 260);

  /// Page / container transforms, hero-level transitions.
  static const Duration slow = Duration(milliseconds: 420);

  /// Card → detail container transform.
  static const Duration containerTransform = Duration(milliseconds: 360);

  /// Per-item stagger delay for list entrances (cap total stagger ~300ms).
  static const Duration stagger = Duration(milliseconds: 40);

  // ── Curves ──────────────────────────────────────────────────────────────────
  /// Default entrance / decelerate curve.
  static const Curve standard = Curves.easeOutCubic;

  /// Symmetric, emphasised movement (shared-element, expand/collapse).
  static const Curve emphasized = Curves.easeInOutCubic;

  /// Quiet press / release.
  static const Curve press = Curves.easeInOut;
}
