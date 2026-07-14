import '../entities/interactive.dart';
import '../value_objects/arrow_id.dart';
import '../value_objects/direction.dart';
import 'face_coord.dart';

/// Una flecha sobre la superficie del cubo: una serpiente cuyo cuerpo ocupa
/// varias celdas contiguas —que **pueden repartirse por varias caras**— y una
/// punta que apunta en una [direction] (local a la cara de la cabeza).
///
/// Es el análogo 3D de `Arrow`, escrito como **entidad paralela independiente**
/// (Opción A): no comparte jerarquía con la flecha 2D, así que añadirla no toca
/// una línea del código plano ya probado (OCP: puro add). Un nivel es 2D *o* 3D,
/// nunca ambos a la vez, así que jamás se mezclan en runtime.
///
/// Implementa [Interactive] (reutilizada del dominio, sin modificarla) para que
/// el tablero la exponga de forma uniforme.
///
/// Igual que la flecha 2D, la contigüidad *sobre la superficie* la valida el
/// agregado ([SurfaceBoard]) al colocarla, porque depende del tamaño de cara y
/// de las costuras (invariante de colección, criterio DDD); aquí solo se validan
/// los invariantes intrínsecos (cuerpo no vacío, sin celdas repetidas).
class CubeArrow implements Interactive {
  final ArrowId id;
  final List<FaceCoord> _body;
  Direction _direction;

  /// Índice en la paleta neón; la capa Framework decide el color real.
  final int colorIndex;

  CubeArrow({
    required this.id,
    required List<FaceCoord> body,
    required this._direction,
    this.colorIndex = 0,
  }) : _body = List.of(body) {
    if (_body.isEmpty) {
      throw ArgumentError('una flecha necesita al menos una celda');
    }
    if (_body.toSet().length != _body.length) {
      throw ArgumentError('el cuerpo de la flecha $id repite celdas');
    }
  }

  /// Celdas que ocupa, ordenadas de cola a cabeza.
  List<FaceCoord> get body => List.unmodifiable(_body);

  /// La celda de la punta.
  FaceCoord get head => _body.last;

  /// Dirección actual de la punta (local a la cara de la cabeza).
  Direction get direction => _direction;

  int get length => _body.length;

  bool occupies(FaceCoord cell) => _body.contains(cell);

  /// Reorienta la punta 90° horario (misma semántica que la flecha 2D).
  @override
  void rotate() => _direction = _direction.clockwise;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is CubeArrow && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'CubeArrow($id, $length celdas, punta $head → ${_direction.name})';
}
