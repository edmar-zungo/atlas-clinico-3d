import 'package:flutter/material.dart';

/// Tokens de cor extraídos diretamente do Design System (DESIGN.md) do Google Stitch
/// para o Atlas Clínico 3D ("Clinical Clarity" Dark Mode & Light Mode).
abstract final class AppColors {
  // Brand & Semantic Accents
  static const Color clinicalTeal = Color(0xFF14B8A6);
  static const Color pharmaIndigo = Color(0xFF6366F1);
  static const Color coralRed = Color(0xFFEF4444);
  static const Color clinicalAmber = Color(0xFFF59E0B);

  // Dark Mode Roles (Default)
  static const Color primary = Color(0xFF14B8A6);
  static const Color onPrimary = Color(0xFF00201C);
  static const Color primaryContainer = Color(0xFF003731);
  static const Color onPrimaryContainer = Color(0xFF71F8E4);

  static const Color secondary = Color(0xFF8083FF);
  static const Color onSecondary = Color(0xFF07006C);
  static const Color secondaryContainer = Color(0xFF2F2EBE);
  static const Color onSecondaryContainer = Color(0xFFE1E0FF);

  static const Color error = Color(0xFFDD3739);
  static const Color onError = Color(0xFF060606);
  static const Color errorContainer = Color(0xFF68000A);
  static const Color onErrorContainer = Color(0xFFFFDAD7);

  static const Color warning = Color(0xFFFFB95F);
  static const Color onWarning = Color(0xFF2A1700);
  static const Color warningContainer = Color(0xFF472A00);
  static const Color onWarningContainer = Color(0xFFFFDDB8);

  static const Color success = Color(0xFF25BFAD);
  static const Color onSuccess = Color(0xFF00201C);
  static const Color successContainer = Color(0xFF003731);
  static const Color onSuccessContainer = Color(0xFF71F8E4);

  // Dark Surfaces
  static const Color surface = Color(0xFF0B1120);
  static const Color surfaceContainerLow = Color(0xFF111827);
  static const Color surfaceContainer = Color(0xFF1E293B);
  static const Color surfaceContainerHigh = Color(0xFF273549);
  static const Color onSurface = Color(0xFFF1F5F9);
  static const Color onSurfaceVariant = Color(0xFF94A3B8);
  static const Color outline = Color(0xFF334155);
  static const Color outlineVariant = Color(0xFF1E293B);

  // Light Mode Surfaces (Alternativa)
  static const Color lightSurface = Color(0xFFF8FAFC);
  static const Color lightSurfaceContainerLow = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainer = Color(0xFFF1F5F9);
  static const Color lightOnSurface = Color(0xFF0F172A);
  static const Color lightOnSurfaceVariant = Color(0xFF475569);
  static const Color lightOutline = Color(0xFFCBD5E1);
}
