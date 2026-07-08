import 'package:flutter/services.dart';

/// **Singleton** (GoF): punto único de vibración háptica del juego.
///
/// Mapea eventos de juego a patrones de HapticFeedback. En plataformas sin
/// motor háptico (macOS, web) las llamadas son no-ops del framework: nunca
/// rompe la partida. Se apaga con el toggle de Vibración de Ajustes.
class HapticsManager {
  HapticsManager._();

  static final HapticsManager instance = HapticsManager._();

  /// Apagado global (ajustes del usuario y tests).
  bool enabled = true;

  /// Dispara el patrón háptico del evento dado:
  /// - `light`: disparo de flecha (impacto ligero)
  /// - `selection`: rotación de punta (click de selección)
  /// - `error`: flecha bloqueada / derrota (vibración corta)
  /// - `success`: victoria (patrón doble de impacto)
  Future<void> play(String event) async {
    if (!enabled) return;
    try {
      switch (event) {
        case 'light':
          await HapticFeedback.lightImpact();
        case 'selection':
          await HapticFeedback.selectionClick();
        case 'error':
          await HapticFeedback.vibrate();
        case 'success':
          await HapticFeedback.heavyImpact();
          await Future<void>.delayed(const Duration(milliseconds: 120));
          await HapticFeedback.lightImpact();
      }
    } catch (_) {
      // Plataforma sin soporte háptico: silencio deliberado.
    }
  }
}
