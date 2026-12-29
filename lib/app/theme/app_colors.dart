import 'package:flutter/material.dart';

/// Paleta clínica editorial com contraste WCAG AA (>= 4.5:1 texto, >= 3:1 limites)
/// e superfícies tonais sóbrias sem excessos visuais.
abstract final class AppColors {
  // Brand & Semantic Accents
  static const Color clinicalTeal = Color(0xFF14B8A6);
  static const Color pharmaIndigo = Color(0xFF818CF8);
  static const Color coralRed = Color(0xFFEF4444);
  static const Color clinicalAmber = Color(0xFFF59E0B);

  // Dark Mode Roles (Editorial Clinical Slate)
  static const Color primary = Color(0xFF14B8A6);
  static const Color onPrimary = Color(0xFF04221F);
  static const Color primaryContainer = Color(0xFF0F2E2B);
  static const Color onPrimaryContainer = Color(0xFF5EEAD4);

  static const Color secondary = Color(0xFF818CF8);
  static const Color onSecondary = Color(0xFF10133D);
  static const Color secondaryContainer = Color(0xFF1E224A);
  static const Color onSecondaryContainer = Color(0xFFC7D2FE);

  static const Color error = Color(0xFFEF4444);
  static const Color onError = Color(0xFF1F0505);
  static const Color errorContainer = Color(0xFF3B1217);
  static const Color onErrorContainer = Color(0xFFFECACA);

  static const Color warning = Color(0xFFFBBF24);
  static const Color onWarning = Color(0xFF271700);
  static const Color warningContainer = Color(0xFF362408);
  static const Color onWarningContainer = Color(0xFFFDE68A);

  static const Color success = Color(0xFF2DD4BF);
  static const Color onSuccess = Color(0xFF04221F);
  static const Color successContainer = Color(0xFF0F2E2B);
  static const Color onSuccessContainer = Color(0xFF5EEAD4);

  // Grounded Tonal Surfaces (sem efeito neon)
  static const Color surface = Color(0xFF0D1117);
  static const Color surfaceContainerLow = Color(0xFF141A22);
  static const Color surfaceContainer = Color(0xFF1B232E);
  static const Color surfaceContainerHigh = Color(0xFF232D3B);
  static const Color onSurface = Color(0xFFF3F6FA);
  static const Color onSurfaceVariant = Color(0xFF9BA7B8);
  static const Color outline = Color(0xFF2B3646);
  static const Color outlineVariant = Color(0xFF1E2733);

  // Light Mode Surfaces
  static const Color lightSurface = Color(0xFFF8FAFC);
  static const Color lightSurfaceContainerLow = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainer = Color(0xFFF1F5F9);
  static const Color lightOnSurface = Color(0xFF0F172A);
  static const Color lightOnSurfaceVariant = Color(0xFF475569);
  static const Color lightOutline = Color(0xFFCBD5E1);
}
