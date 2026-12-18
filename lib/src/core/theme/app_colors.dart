import 'package:flutter/material.dart';

/// Brand palette: a pure-black field with a phosphor-lime accent.
///
/// The values come from the reference the owner supplied:
/// phosphor `#C0F01E`, background `#000000`, essential text `#FFFFFF`.
/// Surfaces are built from black with a low-opacity white overlay so they stay
/// in the same family. No other hue is introduced; white is reserved for the
/// small amount of text that must be read, and secondary text is dim grey.
class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────────────────────
  static const Color phosphor = Color(0xFFC1F21D);
  static const Color phosphorDim = Color(0xFF97BE15);
  static const Color phosphorDeep = Color(0xFF5E7A0A); // accent that reads on white
  static const Color pureBlack = Color(0xFF000000);

  // Black with a low-opacity white overlay: 5% and 9%.
  static const Color surfaceLow = Color(0xFF0C0C0C);
  static const Color surfaceHigh = Color(0xFF161616);
  static const Color surfaceGlassDark = Color(0xD90C0C0C);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = pureBlack;

  // ── Dark mode ──────────────────────────────────────────────────────
  static const Color darkSurface = surfaceLow;
  static const Color darkOnSurface = white;
  static const Color darkScaffold = pureBlack;
  static const Color darkSurfaceElevated = surfaceHigh;
  static const Color darkSurfaceGlass = surfaceGlassDark;

  // Secondary text on black is dim grey, never white at low emphasis.
  static const Color darkTextMuted = Color(0xFF8C8C8C);
  static const Color darkTextSubtle = Color(0xFF5A5A5A);
  static const Color darkDividerSubtle = Color(0xFF1F1F1F);

  // ── Light mode ─────────────────────────────────────────────────────
  static const Color lightSurfaceGlass = Color(0xCCFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightTextMuted = Color(0xFF5A5A5A);
  static const Color lightTextSubtle = Color(0xFF8C8C8C);
  static const Color lightDividerSubtle = Color(0xFFE4E4E4);

  // ── Semantic aliases (all inside the black/lime family) ────────────
  static const Color red = phosphor; // live signal
  static const Color lightRed = phosphor;
  static const Color green = phosphor; // win / positive form
  static const Color darkGreen = phosphorDim;
  static const Color yellow = Color(0xFFB9C86A);
  static const Color blue = Color(0xFFDCDCDC);
  static const Color darkBlue = Color(0xFF3A3A3A);
  static const Color purple = Color(0xFFB0B0B0);
  static const Color deepOrange = Color(0xFFE0E0E0);
  static const Color blueGrey = Color(0xFF6E6E6E);
  static const Color grey = Color(0xFF8C8C8C);
  static const Color darkGrey = Color(0xFF3A3A3A);
  static const Color lightGrey = Color(0xFFF5F5F5);

  // Functional error colour, kept only for failure text and dialogs.
  static const Color error = Color(0xFFFF5C5C);

  // ── Status ─────────────────────────────────────────────────────────
  static const Color onLive = phosphor;
  static const Color onScheduled = Color(0xFF9A9A9A);
  static const Color onEnded = Color(0xFF6E6E6E);

  // ── Gradients ──────────────────────────────────────────────────────
  // Neutral wash used on non-live surfaces.
  static const LinearGradient blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0x14FFFFFF), Color(0x06FFFFFF)],
  );

  // Faint accent wash for live surfaces: a signal, not a background.
  static const LinearGradient redGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0x26C1F21D), Color(0x0AC1F21D)],
  );

  static const LinearGradient liveGradient = redGradient;

  // Header wash: accent fading into black from the leading edge.
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: <Color>[Color(0x1FC1F21D), Color(0x00000000)],
  );
}
