/// Identidad estable de un [Board] dentro del dominio de la App.
///
/// El tablero es un agregado con identidad propia: los niveles lo referencian
/// por [BoardId] (no por composición directa), lo que permite que el mismo
/// diseño de tablero sea reutilizable entre niveles si fuera necesario y que
/// [Level] y [Board] puedan cargarse de forma independiente.
class BoardId {
  final String value;

  const BoardId(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is BoardId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'BoardId($value)';
}
