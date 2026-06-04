import 'cell.dart';

/// Componente del patrón **Composite** utilizado para organizar las celdas del tablero.
///
/// El enunciado pide un Composite de `BoardGroup` y `Cell` para tratar grupos de
/// celdas y celdas individuales de forma uniforme. Una [Cell] es la hoja (leaf)
/// que implementa esta interfaz, y un `BoardGroup` es el nodo compuesto. Cualquier
/// consulta estructural — cuántas celdas hay, dame todas las celdas — se responde
/// de la misma manera sin importar si el receptor es una celda o toda una región.
///
/// Esta contención estructural es independiente de la adyacencia del grafo dirigido
/// que controla el recorrido (que vive en el [Board] como aristas): el Composite
/// dice *qué celdas existen y cómo se agrupan*; el grafo dice *cómo se mueve el
/// personaje entre ellas*.
abstract class BoardComponent {
  /// Número total de celdas hoja bajo este componente.
  int get cellCount;

  /// Lista plana de todas las celdas hoja bajo este componente.
  List<Cell> collectCells();
}
