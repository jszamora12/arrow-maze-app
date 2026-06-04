/// Identidad estable del agregado [Level].
///
/// Añadida más allá de la propuesta del CLAUDE.md por la misma razón DDD que
/// [CellId]: los niveles son entidades persistidas y referenciadas en toda la
/// app y el backend (progreso, leaderboard indexado por nivel), por lo que
/// necesitan una identidad explícita.
class LevelId {
  final String value;

  const LevelId(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is LevelId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'LevelId($value)';
}
