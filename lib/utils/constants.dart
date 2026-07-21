import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String dateFormatPattern = 'dd/MM/yyyy';
  static const String timeFormat12hPattern = 'hh:mm a';
  static const String timeFormat24hPattern = 'HH:mm';

  static const int reminderHour = 7;
  static const int reminderMinute = 0;

  static const String keyThemeMode = 'theme_mode';
  static const String keyLargeText = 'large_text_enabled';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyProfileName = 'profile_name';
  static const String keyProfileBarNumber = 'profile_bar_number';
  static const String keyProfileSpecialisation = 'profile_specialisation';
  static const String keyProfilePhone = 'profile_phone';
  static const String keyProfileEmail = 'profile_email';
  static const String keyProfilePhotoPath = 'profile_photo_path';
  static const String keyProfileCnic = 'profile_cnic';
  static const String keyCourtSyncEnabled = 'court_sync_enabled';
  static const String keyCourtSyncLastRun = 'court_sync_last_run';
  static const String keyCourtSyncDsjDistrict = 'court_sync_dsj_district';
  static const String keyAutoSyncEnabled = 'court_auto_sync_enabled';
  static const String keyReminderHour = 'reminder_hour';
  static const String keyReminderMinute = 'reminder_minute';
  static const String keyExcludedDays = 'excluded_days';
  static const String keyDateFormat = 'date_format';
  static const String keyUse24hTime = 'use_24h_time';
  static const String keyUseDynamicColor = 'use_dynamic_color';
  static const String keyHearingReminderPrefix = 'hearing_reminders_';

  static const double largeTextScaleFactor = 1.2;
  static const double screenPadding = 16;
  static const double filterChipSpacing = 8;
}

class AdvocatoAnimations {
  AdvocatoAnimations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration pageTransition = Duration(milliseconds: 300);
  static const Duration staggeredDelay = Duration(milliseconds: 40);

  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve springCurve = Curves.easeOutBack;
  static const Curve smoothCurve = Curves.easeInOutCubic;
  static const Curve pressCurve = Curves.easeInOut;

  static const double scalePress = 0.97;
  static const double elevationHover = 2.0;
}

class AdvocatoRadius {
  AdvocatoRadius._();

  static const double small = 12;
  static const double medium = 16;
  static const double large = 24;
  static const double pill = 28;

  // Token aliases (preferred names going forward). Kept in sync with the
  // semantic sizes above so existing call sites continue to work.
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;

  /// Standard card corner radius.
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
}

class AdvocatoColors {
  AdvocatoColors._();

  static const Color primaryLight = Color(0xFF2C3E50);
  static const Color primaryDark = Color(0xFF8BA4C7);
  static const Color accent = Color(0xFFB8956A);
  static const Color accentLight = Color(0xFFD4C4A8);
  static const Color surfaceLight = Color(0xFFF7F5F0);
  static const Color surfaceContainerLight = Color(0xFFEFEBE0);
  static const Color backgroundLight = Color(0xFFFAF8F4);
  static const Color surfaceDark = Color(0xFF1E1E2E);
  static const Color surfaceContainerDark = Color(0xFF252540);
  static const Color backgroundDark = Color(0xFF16161E);
  static const Color error = Color(0xFFA04040);
  static const Color success = Color(0xFF3D7A4A);
  static const Color warning = Color(0xFFB8956A);
}
