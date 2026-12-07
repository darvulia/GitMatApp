import 'package:flutter/material.dart';

/// Paleta oficial y tokens de diseño del proyecto Google Stitch `6865743278819428915`
/// Sistema: Kinetic Amber Delivery & Compra de Material Reciclable
class AppColors {
  AppColors._();

  // ── Paleta Kinetic Amber Oficial ───────────────────────────────────────────
  static const Color brandYellow = Color(0xFFF4B23E);       // Primary Amber (#F4B23E)
  static const Color brandYellowLight = Color(0xFFFEF1D8);  // Amber tint (#FEF1D8)
  static const Color brandYellowDeep = Color(0xFFD69121);   // Amber profundo (#D69121)
  static const Color brandDark = Color(0xFF1D2B4F);         // Navy Hero (#1D2B4F)
  static const Color brandDarkSurface = Color(0xFF141E38);  // Deep Navy Ink (#141E38)
  static const Color brandDarkCard = Color(0xFF22325B);     // Navy Card (#22325B)
  static const Color brandDarkDeep = Color(0xFF141E38);     // Navy Border/Text (#141E38)
  static const Color scaffoldBackground = Color(0xFFFBF9F5);// Warm Cream Base (#FBF9F5)
  static const Color surfaceWarm = Color(0xFFFFFBF3);       // Warm Input Surface
  static const Color surfacePure = Color(0xFFFFFFFF);       // White Card Surface
  static const Color brandMuted = Color(0xFF6E7787);        // Muted Slate (#6E7787)

  // ── Bordes y divisores cálidos ─────────────────────────────────────────────
  static const Color borderWarm = Color(0xFFEFE9DC);        // Card & Header border (#EFE9DC)
  static const Color borderAmberSubtle = Color(0xFFEFE9DC); // Compatibilidad tarjetas
  static const Color borderAmberInput = Color(0xFFFDE68A);  // amber-200 para inputs
  static const Color borderNavAmber = Color(0xFFFCD34D);    // amber-300 para nav y CTA

  // ── Semánticos y estados ───────────────────────────────────────────────────
  static const Color success = Color(0xFF059669);           // emerald-600
  static const Color successBg = Color(0xFFF0FDF4);
  static const Color warning = Color(0xFFD97706);           // Alerta / Merma
  static const Color warningBg = Color(0xFFFFFBEB);
  static const Color error = Color(0xFFBA1A1A);             // Error / Saldo negativo
  static const Color errorBg = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF0284C7);

  // ── Metales ────────────────────────────────────────────────────────────────
  static const Color colorAcero = Color(0xFF64748B);
  static const Color colorBronce = Color(0xFFB45309);
  static const Color colorCobre = Color(0xFFD69121);
  static const Color colorAluminio = Color(0xFF141E38);

  // ── Aliases para compatibilidad con código existente ───────────────────────
  static const Color primary = brandYellow;
  static const Color primaryDark = brandDark;
  static const Color primaryLight = brandYellowLight;
  static const Color secondary = brandYellowDeep;
  static const Color secondaryDark = brandDarkSurface;
  static const Color secondaryLight = brandYellow;
  static const Color background = scaffoldBackground;
  static const Color surface = surfacePure;
  static const Color surfaceVariant = surfaceWarm;
  static const Color textPrimary = brandDarkSurface;
  static const Color textSecondary = brandMuted;
  static const Color textDisabled = Color(0xFFA0AAB9);
  static const Color waste = warning;
  static const Color divider = Color(0xFFEFE9DC);
  static const Color border = borderWarm;
}

/// Sombras físicas calibradas del diseño HTML / Stitch
class AppShadows {
  AppShadows._();

  static const BoxShadow soft = BoxShadow(
    color: Color(0x0F1D2B4F), // rgba(29, 43, 79, 0.06)
    blurRadius: 20,
    offset: Offset(0, 4),
    spreadRadius: -2,
  );

  static const BoxShadow nav = BoxShadow(
    color: Color(0x40F4B23E), // rgba(244, 178, 62, 0.25)
    blurRadius: 24,
    offset: Offset(0, -4),
  );

  static const BoxShadow button = BoxShadow(
    color: Color(0x1A1D2B4F),
    blurRadius: 10,
    offset: Offset(0, 4),
  );

  static const BoxShadow cardDark = BoxShadow(
    color: Color(0x59141E38), // rgba(20, 30, 56, 0.35)
    blurRadius: 30,
    offset: Offset(0, 12),
    spreadRadius: -8,
  );

  static const BoxShadow cta = BoxShadow(
    color: Color(0x73F4B23E), // rgba(244, 178, 62, 0.45)
    blurRadius: 24,
    offset: Offset(0, 8),
    spreadRadius: -4,
  );
}
