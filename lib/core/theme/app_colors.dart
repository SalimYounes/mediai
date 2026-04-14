import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand palette ─────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF0D7377);       // Deep teal
  static const Color primaryLight = Color(0xFF0AB5B5);  // Deep softer teal
  static const Color primaryDark = Color(0xFF0A575A);   // Darker teal for depth
  static const Color secondary = Color(0xFF089D9D);     // Gradient end color

  // ── Semantic colors ───────────────────────────────────────────────────────
  static const Color urgent = Color(0xFFFF6B35);        // warm coral/orange
  static const Color high = Color(0xFFFF4B4B);          // Red
  static const Color moderate = Color(0xFFF4A261);      // amber
  static const Color low = Color(0xFF55A630);           // mint green
  static const Color healthy = Color(0xFF00B894);       // bright mint
  static const Color error = Color(0xFFFF6B6B);         // Coral error

  // ── Neutrals ──────────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF5FFFE);    // very soft warm white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color shadow = Color(0xFF2C1E16);        // Warmer shadow color
  static const Color divider = Color(0xFFE0EAE9);
  static const Color border = Color(0xFFDDE2E8);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1C2B2B);   // slightly softer dark text
  static const Color textSecondary = Color(0xFF546E7A);
  static const Color textHint = Color(0xFF90A4AE);

  // ── Dark theme ────────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkCard = Color(0xFF21262D);
  static const Color darkText = Color(0xFFE6EDF3);
  static const Color darkTextSecondary = Color(0xFF8B949E);

  // ── Urgency level helpers ──────────────────────────────────────────────────
  static Color urgencyColor(String level) {
    switch (level.toLowerCase()) {
      case 'critique':
      case 'critical':
        return urgent;
      case 'élevé':
      case 'high':
        return high;
      case 'modéré':
      case 'moderate':
        return moderate;
      default:
        return low;
    }
  }

  // ── BACKWARD COMPAT aliases ────────────────────────────────────────────────
  static const Color primaryColor      = primary;
  static const Color primaryColorLight = primaryLight;
  static const Color secondaryColor    = secondary;
  static const Color dangerColor       = urgent;
  static const Color warningColor      = high;
  static const Color successColor      = healthy;
  static const Color backgroundColor   = background;
  static const Color cardColor         = surface;
  static const Color cardColorDark     = darkCard;
  static const Color backgroundDark    = darkBackground;
  static const Color textPrimaryDark   = darkText;
  static const Color textSecondaryDark = darkTextSecondary;

  // New gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
