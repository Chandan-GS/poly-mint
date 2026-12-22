import 'package:flutter/material.dart';

/// PolyMint Dark Luxury palette (Oura / Whoop direction).
///
/// Solid matte obsidian surfaces, 1px hairlines, restrained sage-emerald
/// accent, muted mineral resin colors. Zero gradients anywhere.
abstract class AppColors {
  // --- Dark-first matte obsidian neutrals ---
  static const Color paperDark = Color(0xFF090A0C); // canvas
  static const Color surfaceDark = Color(0xFF111317); // elevated card
  static const Color recessDark = Color(0xFF0D0F13); // recessed well / track
  static const Color navDark = Color(0xFF0B0D10); // anchored bottom bar
  static const Color hairlineDark = Color(0x12FFFFFF); // ~7% white
  static const Color hairlineStrongDark = Color(0x1FFFFFFF); // ~12% white
  static const Color inkDark = Color(0xFFF3F4F6);
  static const Color mutedDark = Color(0xFF9AA1AE);
  static const Color faintDark = Color(0xFF5B626F);

  // --- Optional Light Mode (warm alabaster) ---
  static const Color paper = Color(0xFFF4F3EF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color recess = Color(0xFFECEAE4);
  static const Color navLight = Color(0xFFF9F8F5);
  static const Color hairline = Color(0x140F172A); // ~8% ink
  static const Color hairlineStrong = Color(0x240F172A); // ~14% ink
  static const Color ink = Color(0xFF111317);
  static const Color muted = Color(0xFF555C68);
  static const Color faint = Color(0xFF89909C);

  // --- Refined solid accents (no gradients) ---
  static const Color sage = Color(0xFF52C48D); // dark-mode primary accent
  static const Color sageLight = Color(0xFF1C6E4E); // light-mode primary accent
  static const Color sageSoftDark = Color(0x1F52C48D);
  static const Color sageSoftLight = Color(0x171C6E4E);
  static const Color champagne = Color(0xFFD6C39A);
  static const Color champagneLight = Color(0xFF9A7B3E);
  static const Color silver = Color(0xFFB0B7C3);
  static const Color bronze = Color(0xFFB88C68);

  // --- Semantic (muted, functional) ---
  static const Color verified = sage;
  static const Color review = Color(0xFFD4A359);
  static const Color rejected = Color(0xFFE06C65);

  // Legacy aliases kept so all modules and tests stay compatible.
  static const Color primary = sageLight;
  static const Color primaryDark = Color(0xFF14523A);
  static const Color accent = sage;
  static const Color accentDark = sage;
  static const Color accentWash = sageSoftDark;
  static const Color seed = sage;
  static const Color success = verified;
  static const Color warning = review;
  static const Color danger = rejected;
  static const Color info = Color(0xFF6B9BD2);
  static const Color slate = muted;
  static const Color mist = recess;

  /// Muted mineral/botanical resin tones (never neon).
  static const Map<String, Color> polymerAccents = {
    '1-PET': Color(0xFF6B9BD2),
    '2-HDPE': Color(0xFF52C48D),
    '3-PVC': Color(0xFFD4756E),
    '4-LDPE': Color(0xFF9B87C4),
    '5-PP': Color(0xFFD6B26B),
    '6-PS': Color(0xFF5FB3B3),
    '7-Other': Color(0xFF7A828E),
  };

  static Color forPolymer(String code) => polymerAccents[code] ?? mutedDark;

  /// Theme-aware primary sage accent.
  static Color sageOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? sage : sageLight;

  /// Theme-aware soft sage wash fill.
  static Color sageSoftOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? sageSoftDark
      : sageSoftLight;

  /// Theme-aware recessed surface.
  static Color recessOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? recessDark : recess;

  /// Theme-aware subtle progress track.
  static Color trackOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0x14FFFFFF)
      : const Color(0x140F172A);

  /// Theme-aware bottom nav surface.
  static Color navOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? navDark : navLight;

  /// Theme-aware champagne rank #1 color.
  static Color champagneOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? champagne
      : champagneLight;
}
