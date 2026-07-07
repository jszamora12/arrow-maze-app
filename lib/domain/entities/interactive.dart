/// Interfaz de capacidad para los elementos que el jugador puede rotar.
///
/// Punto de **Segregación de Interfaces (ISP)** del dominio: el código que
/// reorienta una punta depende de esta capacidad y no de toda la API de la
/// entidad. En el juego base la rotación es una acción opcional con penitencia
/// (gasta movimiento); los tiles del tablero no la implementan.
abstract interface class Interactive {
  /// Rotar 90° en sentido horario.
  void rotate();
}
