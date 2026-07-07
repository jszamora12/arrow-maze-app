/// Identidad estable de una flecha dentro del tablero.
///
/// Las flechas son entidades (se despejan, pueden rotarse): necesitan identidad
/// explícita más allá de sus celdas, igual que [CellId] identifica tiles.
class ArrowId {
  final String value;

  const ArrowId(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ArrowId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'ArrowId($value)';
}
