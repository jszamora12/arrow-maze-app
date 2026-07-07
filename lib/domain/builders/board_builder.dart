import '../entities/board.dart';

/// Interfaz del patrón **Builder** para construir tableros pieza a pieza.
///
/// El Director alimenta al builder con datos crudos (mapas parseados del JSON
/// del nivel) en el orden correcto; el builder concreto decide cómo convertir
/// cada pieza en objetos del dominio.
abstract class BoardBuilder {
  /// Agrega un tile del tablero desde sus datos crudos.
  void addCell(Map<String, dynamic> data);

  /// Agrega una flecha desde sus datos crudos.
  void addArrow(Map<String, dynamic> data);

  /// Ensambla el tablero validando los invariantes del agregado.
  Board build();

  /// Limpia el estado interno para construir otro tablero.
  void reset();
}
