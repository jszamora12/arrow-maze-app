import '../value_objects/arrow_id.dart';
import '../value_objects/direction.dart';
import '../value_objects/position.dart';
import 'interactive.dart';

/// Una flecha del puzzle: un cuerpo tipo serpiente que ocupa varias celdas
/// contiguas y una punta que apunta en una [direction].
///
/// Es una *entidad* (identidad por [ArrowId], estado mutable: puede rotarse y
/// despejarse del tablero). El cuerpo se guarda ordenado de cola a cabeza;
/// [head] es la celda de la punta. Al dispararse, todo el cuerpo se traslada
/// rígidamente en [direction] — esa simulación vive en `ArrowFiringService`
/// (SRP: la entidad conoce su forma, el servicio conoce la física del tablero).
///
/// Implementa [Interactive] (ISP): rotar la punta es la acción opcional con
/// penitencia; el disparo no la necesita.
class Arrow implements Interactive {
  final ArrowId id;
  final List<Position> _body;
  Direction _direction;

  /// Índice en la paleta de colores neón; la capa Framework decide el color real.
  final int colorIndex;

  Arrow({
    required this.id,
    required List<Position> body,
    required this._direction,
    this.colorIndex = 0,
  }) : _body = List.of(body) {
    if (_body.isEmpty) {
      throw ArgumentError('una flecha necesita al menos una celda');
    }
    if (_body.toSet().length != _body.length) {
      throw ArgumentError('el cuerpo de la flecha $id repite celdas');
    }
    for (var i = 0; i < _body.length - 1; i++) {
      if (!_body[i].isAdjacentTo(_body[i + 1])) {
        throw ArgumentError(
            'el cuerpo de la flecha $id no es contiguo entre ${_body[i]} y ${_body[i + 1]}');
      }
    }
  }

  /// Celdas que ocupa, ordenadas de cola a cabeza.
  List<Position> get body => List.unmodifiable(_body);

  /// La celda de la punta.
  Position get head => _body.last;

  /// Dirección actual de la punta.
  Direction get direction => _direction;

  int get length => _body.length;

  bool occupies(Position position) => _body.contains(position);

  /// El cuerpo trasladado [steps] celdas hacia adelante, reptando a lo largo
  /// de su propio camino (simulación del vuelo; no muta la flecha).
  List<Position> translatedBody(int steps) {
    if (steps == 0) return List.of(_body);

    final path = List<Position>.of(_body);
    for (var i = 1; i <= steps; i++) {
      path.add(head.translated(_direction, i));
    }
    
    return path.sublist(path.length - _body.length);
  }

  /// Acción opcional con penitencia: reorienta la punta 90° horario.
  @override
  void rotate() => _direction = _direction.clockwise;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Arrow && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Arrow($id, $length celdas, punta $head → $_direction)';
}
