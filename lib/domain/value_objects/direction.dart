/// Cardinal direction an arrow can point to and, equivalently, the label of a
/// directed edge in the board graph.
///
/// Modelled as an enhanced enum so it stays a pure, immutable Value Object with
/// behaviour but no identity. Rotation is defined here (the player rotates a
/// cell's arrow) instead of leaking into the entities that hold a [Direction].
///
/// The declaration order encodes the clockwise cycle: up → right → down → left.
enum Direction {
  up,
  right,
  down,
  left;

  /// The direction reached by rotating 90° clockwise (a single player tap).
  Direction get clockwise => Direction.values[(index + 1) % Direction.values.length];

  /// The direction reached by rotating 90° counter-clockwise.
  Direction get counterClockwise =>
      Direction.values[(index + 3) % Direction.values.length];

  /// The direction pointing the opposite way (180°).
  Direction get opposite => Direction.values[(index + 2) % Direction.values.length];
}
