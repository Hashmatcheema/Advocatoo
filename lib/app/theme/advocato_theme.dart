import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/constants.dart';

ThemeData buildAdvocatoLightTheme() {
  return _applyTypography(_buildTheme(Brightness.light));
}

ThemeData buildAdvocatoDarkTheme() {
  return _applyTypography(_buildTheme(Brightness.dark));
}

ThemeData _buildTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;

  final ColorScheme colorScheme = isLight
      ? ColorScheme.light(
          primary: AdvocatoColors.primaryLight,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFD6DEE8),
          onPrimaryContainer: const Color(0xFF1A2B3D),
          secondary: AdvocatoColors.accent,
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFEDE4D4),
          onSecondaryContainer: const Color(0xFF3D3225),
          tertiary: const Color(0xFF8B7355),
          onTertiary: Colors.white,
          surface: AdvocatoColors.surfaceLight,
          onSurface: const Color(0xFF1C1B1A),
          surfaceContainerLowest: const Color(0xFFFFFEFB),
          surfaceContainerLow: const Color(0xFFF2EFE8),
          surfaceContainer: const Color(0xFFEFEBE0),
          surfaceContainerHigh: const Color(0xFFE9E5DA),
          surfaceContainerHighest: AdvocatoColors.surfaceContainerLight,
          onSurfaceVariant: const Color(0xFF4F4D4A),
          outline: const Color(0xFF7F7D79),
          outlineVariant: const Color(0xFFC8C5C0),
          error: AdvocatoColors.error,
          onError: Colors.white,
          errorContainer: const Color(0xFFF2D8D8),
          onErrorContainer: const Color(0xFF3B1111),
          inverseSurface: const Color(0xFF31302E),
          shadow: const Color(0xFF1C1B1A),
        )
      : ColorScheme.dark(
          surface: AdvocatoColors.surfaceDark,
          onSurface: const Color(0xFFE5E4E0),
          primary: AdvocatoColors.primaryDark,
          onPrimary: const Color(0xFF14202E),
          primaryContainer: const Color(0xFF2A3F58),
          onPrimaryContainer: const Color(0xFFD5DFEA),
          secondary: const Color(0xFFD4C4A8),
          onSecondary: const Color(0xFF2D2418),
          secondaryContainer: const Color(0xFF4A3F30),
          onSecondaryContainer: const Color(0xFFEDE4D4),
          tertiary: const Color(0xFFA3947A),
          onTertiary: const Color(0xFF241E14),
          surfaceContainerLowest: const Color(0xFF101216),
          surfaceContainerLow: const Color(0xFF1A1D22),
          surfaceContainer: AdvocatoColors.surfaceContainerDark,
          surfaceContainerHigh: const Color(0xFF23262D),
          surfaceContainerHighest: const Color(0xFF282C34),
          onSurfaceVariant: const Color(0xFFC4C6CB),
          outline: const Color(0xFF8A8D94),
          outlineVariant: const Color(0xFF373B43),
          error: const Color(0xFFCF6679),
          onError: const Color(0xFF3B1111),
          errorContainer: const Color(0xFF5C1B1B),
          onErrorContainer: const Color(0xFFF2D8D8),
          inverseSurface: const Color(0xFFE5E4E0),
          shadow: const Color(0xFF000000),
        );

  // Cards must read as a layer above the background in both modes: warm
  // near-white paper in light, a translucent "glass" white overlay in dark.
  final Color cardColor = isLight
      ? AdvocatoColors.cardLight
      : Colors.white.withValues(alpha: 0.055);
  final BorderSide cardSide = BorderSide(
    color: isLight
        ? colorScheme.outlineVariant.withValues(alpha: 0.45)
        : Colors.white.withValues(alpha: 0.09),
    width: 0.7,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: true,
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AdvocatoRadius.card,
        side: cardSide,
      ),
      color: cardColor,
      surfaceTintColor: Colors.transparent,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.06),
    ),
    // Translucent so the frosted (blurred) bar in AppShell lets content
    // glide underneath — same glass treatment in both modes.
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      backgroundColor: isLight
          ? AdvocatoColors.surfaceLight.withValues(alpha: 0.82)
          : AdvocatoColors.surfaceDark.withValues(alpha: 0.78),
      indicatorColor: colorScheme.secondaryContainer.withValues(alpha: 0.5),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colorScheme.primary,
          );
        }
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: colorScheme.onSurfaceVariant,
        );
      }),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AdvocatoColors.accent,
      foregroundColor: Colors.white,
      elevation: 2,
      highlightElevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onSecondaryContainer;
          }
          return colorScheme.onSurface;
        }),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.secondaryContainer;
          }
          return Colors.transparent;
        }),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
          ),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        foregroundColor: colorScheme.onPrimary,
        backgroundColor: colorScheme.primary,
        // Explicit disabled colors: without these, styleFrom pins the primary
        // background to every state, hiding the in-button loading spinner.
        disabledForegroundColor: colorScheme.onSurface.withValues(alpha: 0.38),
        disabledBackgroundColor: colorScheme.onSurface.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
        ),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.primary,
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        borderSide: BorderSide(color: colorScheme.outlineVariant, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        borderSide: BorderSide(color: colorScheme.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
      ),
      labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      hintStyle: TextStyle(
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
      ),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.large),
      ),
      elevation: 2,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.small),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AdvocatoRadius.large),
          topRight: Radius.circular(AdvocatoRadius.large),
        ),
      ),
      showDragHandle: true,
      elevation: 2,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant.withValues(alpha: 0.5),
      thickness: 0.5,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(
        color: colorScheme.outlineVariant.withValues(alpha: 0.6),
      ),
      elevation: 0,
      pressElevation: 1,
      backgroundColor: colorScheme.surface,
      selectedColor: colorScheme.secondaryContainer,
      labelStyle: TextStyle(color: colorScheme.onSurface),
      secondaryLabelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
    ),
    popupMenuTheme: PopupMenuThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
      ),
      elevation: 3,
      color: colorScheme.surfaceContainerHigh,
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        elevation: WidgetStatePropertyAll(3),
        shadowColor: WidgetStatePropertyAll(
          colorScheme.shadow.withValues(alpha: 0.12),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
            side: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
          ),
        ),
        backgroundColor: WidgetStatePropertyAll(
          colorScheme.surfaceContainerHigh,
        ),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: colorScheme.onSurface,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: WidgetStatePropertyAll(0),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        ),
      ),
      backgroundColor: WidgetStatePropertyAll(
        isLight
            ? AdvocatoColors.surfaceContainerLight
            : Colors.white.withValues(alpha: 0.07),
      ),
      padding: const WidgetStatePropertyAll<EdgeInsets>(
        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
  );
}

ThemeData _applyTypography(ThemeData base) {
  return base.copyWith(textTheme: GoogleFonts.interTextTheme(base.textTheme));
}
