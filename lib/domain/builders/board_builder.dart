import '../entities/board.dart';

/// **Builder** (interfaz): contrato para construir un [Board] paso a paso.
///
/// Separa la construcción del tablero de su representación final, permitiendo
/// que el mismo proceso de construcción produzca tableros desde distintas fuentes
/// (JSON, YAML, base de datos) sin modificar el código cliente. El [BoardFromJsonDirector]
/// orquesta este proceso; las implementaciones concretas ([JsonBoardBuilder]) se
/// encargan de los detalles de cada formato.
abstract interface class BoardBuilder {
  /// Añade una celda al tablero en construcción.
  /// [data] es un mapa con al menos: 'id', 'type', 'row', 'col'.
  /// Las celdas de flecha incluyen adicionalmente 'direction'.
  void addCell(Map<String, dynamic> data);

  /// Añade una arista dirigida al grafo del tablero.
  /// [data] contiene: 'from' (CellId), 'direction', 'to' (CellId).
  void addEdge(Map<String, dynamic> data);

  /// Ensambla y devuelve el [Board] con las celdas y aristas añadidas.
  Board build();

  /// Reinicia el estado interno para reutilizar el builder.
  void reset();
}
