import 'package:flutter/material.dart';

/// Paleta neón del juego: cada flecha usa el color de su colorIndex.
/// Vive en Framework: el dominio solo conoce índices, nunca colores.
abstract final class NeonPalette {
  static const Color background = Color(0xFF0B0E1C);
  static const Color tile = Color(0xFF171B2E);
  static const Color tileBorder = Color(0xFF232A45);
  static const Color wall = Color(0xFF3A4160);

  static const List<Color> arrows = [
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
      arrows[colorIndex % arrows.length];
}
