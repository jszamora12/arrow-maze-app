/// Identidad estable de un nodo [Cell] dentro del grafo del tablero.
///
/// Las celdas son entidades (su estado de flecha cambia durante la sesión), por
/// lo que DDD exige una identidad explícita en lugar de depender de referencias
/// de objetos. Este Objeto de Valor es esa identidad. No estaba en la propuesta
/// original del CLAUDE.md; se añade porque un tablero-grafo direcciona sus nodos
/// y aristas por id, no por posición (dos diseños podrían compartir coordenada).
class CellId {
  final String value;

  const CellId(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is CellId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'CellId($value)';
}
