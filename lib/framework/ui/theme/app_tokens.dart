/// Design tokens de la app: TODO color, tamaño, espaciado, radio y duración
/// sale de aquí. Los widgets no declaran valores visuales propios — cambiar
/// la identidad visual del juego es editar este archivo.
library;

import 'package:flutter/material.dart';

/// Paleta de color. Base oscura con tres roles de acción diferenciados:
/// [primary] (acción/éxito, verde-menta), [accent] (recompensa/puntuación,
/// ámbar) y [danger] (error/derrota).
abstract final class AppColors {
  // --- Superficies ---
  static const Color background = Color(0xFF0B0E1C);
  static const Color surface = Color(0xFF151A2E);
  static const Color surfaceRaised = Color(0xFF1C2340);
  static const Color outline = Color(0xFF2B3355);

  // --- Texto ---
  static const Color textPrimary = Color(0xFFEAF0FF);
  static const Color textSecondary = Color(0xFF8B93B5);

  // --- Acciones ---
  static const Color primary = Color(0xFF39FF6A); // acción / éxito
  static const Color accent = Color(0xFFFFC53D); // recompensa / score
  static const Color danger = Color(0xFFFF4757); // error / derrota

  // --- Tablero ---
  /// Punto del dot-grid de celdas vacías (~8% de blanco).
  static const Color dotGrid = Color(0x14FFFFFF);
  static const Color wall = Color(0xFF343B5E);
  static const Color wallBorder = Color(0xFF485079);

  /// Paleta neón de flechas; el dominio solo conoce el colorIndex.
  static const List<Color> arrowPalette = [
    Color(0xFF39FF6A), // verde
    Color(0xFFFFE535), // amarillo
    Color(0xFFFF4FD8), // rosa
    Color(0xFF39D8FF), // cian
    Color(0xFFB44FFF), // púrpura
    Color(0xFFFF8A2B), // naranja
    Color(0xFFFF4757), // rojo
    Color(0xFF4F7BFF), // azul
    Color(0xFF2BFFC4), // turquesa
    Color(0xFFC8FF4F), // lima
  ];

  static Color arrowColor(int colorIndex) =>
      arrowPalette[colorIndex % arrowPalette.length];
}

/// Escala de espaciado (múltiplos de 4).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Radios de esquina.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

/// Familias tipográficas empaquetadas (assets/fonts, licencia OFL).
abstract final class AppFonts {
  /// Display: títulos, contadores, números protagonistas.
  static const String display = 'Rajdhani';

  /// Cuerpo: texto legible de párrafos, labels y controles.
  static const String body = 'TitilliumWeb';
}

/// Escala tipográfica (jerarquía display / headline / title / body / caption).
abstract final class AppTextSizes {
  static const double display = 44;
  static const double headline = 30;
  static const double title = 20;
  static const double body = 15;
  static const double caption = 12;
}

/// Duraciones de animación estándar.
abstract final class AppDurations {
  static const Duration short = Duration(milliseconds: 200);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
}

/// Parámetros visuales del tablero (proporciones relativas al tamaño de celda).
abstract final class BoardTokens {
  /// Radio del punto del dot-grid.
  static const double dotRadiusFactor = 0.05;

  /// Grosor del cuerpo de una flecha (trazo fino: ~⅓ del diseño anterior).
  static const double arrowStrokeFactor = 0.11;

  /// Multiplicador de ancho del glow respecto al cuerpo.
  static const double glowWidthFactor = 2.4;
  static const double glowAlpha = 0.35;
  static const double glowBlurSigma = 5;

  /// Geometría de la punta triangular.
  static const double headTipFactor = 0.44;
  static const double headBaseFactor = 0.12;
  static const double headHalfWidthFactor = 0.21;

  /// Paredes.
  static const double wallInset = 5;
  static const double wallRadiusFactor = 0.22;

  /// Límites de zoom del tablero (permite alejar y acercar).
  static const double minScale = 0.7;
  static const double maxScale = 3.5;

  /// Margen de desborde del viewer para que el tablero no se recorte
  /// al hacer zoom out ni al panear.
  static const double viewerMargin = 96;
}
