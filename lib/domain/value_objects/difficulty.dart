/// Nivel de dificultad de un nivel del juego.
///
/// El enunciado pide dificultad progresiva (fácil, medio, difícil). Se modela
/// como Objeto de Valor (enum enriquecido) que lleva un [scoreMultiplier] para
/// que los niveles más difíciles otorguen más puntos sin que el código de
/// puntuación tenga que ramificar según el nivel — ese conocimiento vive en el
/// propio nivel de dificultad (principio OCP).
enum Difficulty {
  easy(1.0),
  medium(1.5),
  hard(2.0);

  /// Multiplicador que se aplica a los puntos base al calcular la puntuación.
  final double scoreMultiplier;

  const Difficulty(this.scoreMultiplier);
}
