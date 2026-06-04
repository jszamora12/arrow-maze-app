/// Difficulty tier of a level.
///
/// The enunciado calls for progressive difficulty (fácil, medio, difícil). It
/// is modelled as a Value Object (enhanced enum) carrying a [scoreMultiplier]
/// so that harder levels reward more points without the scoring code branching
/// on the tier — that knowledge lives with the tier itself (OCP-friendly).
enum Difficulty {
  easy(1.0),
  medium(1.5),
  hard(2.0);

  final double scoreMultiplier;

  const Difficulty(this.scoreMultiplier);
}
