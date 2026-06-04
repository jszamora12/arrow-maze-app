/// Stable identity of a [Cell] node within the board graph.
///
/// Cells are entities (their arrow state changes over a session) so DDD asks
/// for an explicit identity rather than relying on object references. This VO
/// is that identity. It was not in the original CLAUDE.md proposal; it is added
/// because a directed-graph board addresses its nodes and edges by id, not by
/// position (two layouts could share a coordinate).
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
