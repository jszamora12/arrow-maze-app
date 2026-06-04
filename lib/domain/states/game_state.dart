/// Se lanza cuando se solicita una transición que el estado actual prohíbe.
class InvalidStateTransitionException implements Exception {
  final String message;
  const InvalidStateTransitionException(this.message);

  @override
  String toString() => 'InvalidStateTransitionException: $message';
}

/// Patrón **State** para el ciclo de vida del juego.
///
/// Cada estado concreto decide qué transiciones son legales y qué puede hacer
/// la sesión mientras está en él ([canRotate], [canMove]). Las transiciones
/// ilegales lanzan excepción en lugar de ignorarse silenciosamente, para que
/// el mal uso se detecte en los tests. El `GameSession` delega el comportamiento
/// a su estado actual en lugar de ramificar con un enum, lo que hace que añadir
/// un nuevo estado sea cerrado a modificación (principio OCP).
///
/// Ciclo de vida: Menú →(iniciar)→ Jugando ⇄(pausar/reanudar) Pausado, y desde
/// Jugando ya sea →(ganar)→ Victoria o →(perder)→ GameOver (ambos terminales).
abstract class GameState {
  const GameState();

  /// Nombre legible del estado (para mensajes de error y debug).
  String get name;

  /// Si el jugador puede rotar celdas en este estado.
  bool get canRotate;

  /// Si el personaje puede moverse en este estado.
  bool get canMove;

  /// Si este estado es terminal (no hay transiciones desde él).
  bool get isTerminal;

  GameState start() => _rechazar('iniciar');
  GameState pause() => _rechazar('pausar');
  GameState resume() => _rechazar('reanudar');
  GameState win() => _rechazar('ganar');
  GameState lose() => _rechazar('perder');

  Never _rechazar(String accion) =>
      throw InvalidStateTransitionException(
          'no se puede "$accion" desde el estado $name');

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => name;
}

/// En el menú principal, sin nivel en progreso. La única salida es iniciar el juego.
class MenuState extends GameState {
  const MenuState();

  @override
  String get name => 'Menú';
  @override
  bool get canRotate => false;
  @override
  bool get canMove => false;
  @override
  bool get isTerminal => false;

  @override
  GameState start() => const PlayingState();
}

/// Jugando activamente: el jugador puede rotar flechas y el personaje puede moverse.
class PlayingState extends GameState {
  const PlayingState();

  @override
  String get name => 'Jugando';
  @override
  bool get canRotate => true;
  @override
  bool get canMove => true;
  @override
  bool get isTerminal => false;

  @override
  GameState pause() => const PausedState();
  @override
  GameState win() => const VictoryState();
  @override
  GameState lose() => const GameOverState();
}

/// Pausado: congelado, sin rotación ni movimiento, hasta que se reanude.
class PausedState extends GameState {
  const PausedState();

  @override
  String get name => 'Pausado';
  @override
  bool get canRotate => false;
  @override
  bool get canMove => false;
  @override
  bool get isTerminal => false;

  @override
  GameState resume() => const PlayingState();
}

/// Terminal: el nivel fue resuelto exitosamente.
class VictoryState extends GameState {
  const VictoryState();

  @override
  String get name => 'Victoria';
  @override
  bool get canRotate => false;
  @override
  bool get canMove => false;
  @override
  bool get isTerminal => true;
}

/// Terminal: la partida falló (bloqueado o sin tiempo).
class GameOverState extends GameState {
  const GameOverState();

  @override
  String get name => 'GameOver';
  @override
  bool get canRotate => false;
  @override
  bool get canMove => false;
  @override
  bool get isTerminal => true;
}
