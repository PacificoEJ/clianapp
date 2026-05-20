import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Color palette — mirrors clians.css :root variables ────────────────────────
class C {
  C._();
  static const bg       = Color(0xFF0C0E14);
  static const bg2      = Color(0xFF12151E);
  static const bg3      = Color(0xFF181C28);
  static const surface  = Color(0xFF1E2334);
  static const surface2 = Color(0xFF252C3E);
  static const border   = Color(0xFF2A3150);
  static const border2  = Color(0xFF3A4570);
  static const text     = Color(0xFFE8ECF4);
  static const text2    = Color(0xFF8A95B0);
  static const text3    = Color(0xFF5A647A);
  static const accent   = Color(0xFF4F7EF8);
  static const accent2  = Color(0xFF6B94FF);
  static const green    = Color(0xFF34D399);
  static const yellow   = Color(0xFFFBBF24);
  static const orange   = Color(0xFFF97316);
  static const red      = Color(0xFFF87171);
  static const teal     = Color(0xFF22D3EE);

  // Glow / overlay helpers
  static const accentGlow = Color(0x404F7EF8); // 25% opacity
}

// ── Status helpers ─────────────────────────────────────────────────────────────
Color statusBg(String status) {
  switch (status.toLowerCase()) {
    case 'open':        return C.teal.withValues(alpha: 0.12);
    case 'inprogress':  return C.yellow.withValues(alpha: 0.12);
    case 'resolved':    return C.green.withValues(alpha: 0.12);
    case 'closed':      return C.text3.withValues(alpha: 0.18);
    case 'rejected':    return C.red.withValues(alpha: 0.12);
    default:            return C.surface2;
  }
}

Color statusFg(String status) {
  switch (status.toLowerCase()) {
    case 'open':        return C.teal;
    case 'inprogress':  return C.yellow;
    case 'resolved':    return C.green;
    case 'closed':      return C.text3;
    case 'rejected':    return C.red;
    default:            return C.text2;
  }
}

String statusLabel(String status) {
  switch (status.toLowerCase()) {
    case 'open':        return 'Open';
    case 'inprogress':  return 'In Progress';
    case 'resolved':    return 'Resolved';
    case 'closed':      return 'Closed';
    case 'rejected':    return 'Rejected';
    default:            return status;
  }
}

// ── ThemeData ─────────────────────────────────────────────────────────────────
ThemeData buildAppTheme() {
  final base = ThemeData(brightness: Brightness.dark);
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    cardColor: C.surface,
    colorScheme: const ColorScheme.dark(
      primary:   C.accent,
      secondary: C.teal,
      surface:   C.surface,
      error:     C.red,
    ),
    textTheme: GoogleFonts.soraTextTheme(base.textTheme).apply(
      bodyColor:    C.text,
      displayColor: C.text,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor:  C.bg2,
      foregroundColor:  C.text,
      elevation:        0,
      centerTitle:      false,
      titleTextStyle: GoogleFonts.sora(
        color: C.text,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: const IconThemeData(color: C.text2),
      surfaceTintColor: Colors.transparent,
      shape: const Border(
        bottom: BorderSide(color: C.border, width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.bg3,
      labelStyle: GoogleFonts.sora(color: C.text2, fontSize: 12),
      hintStyle:  GoogleFonts.sora(color: C.text3, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide:   const BorderSide(color: C.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide:   const BorderSide(color: C.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide:   const BorderSide(color: C.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide:   const BorderSide(color: C.red, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: C.accent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 14),
        textStyle: GoogleFonts.sora(fontSize: 14, fontWeight: FontWeight.w600),
        elevation: 0,
      ),
    ),
    dividerColor: C.border,
    dividerTheme: const DividerThemeData(color: C.border, space: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: C.surface,
      contentTextStyle: GoogleFonts.sora(color: C.text, fontSize: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: C.border),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: C.surface2,
      labelStyle: GoogleFonts.sora(fontSize: 11, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide.none,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: C.accent,
      foregroundColor: Colors.white,
      elevation: 4,
    ),
  );
}
