import 'package:arrow_maze_app/adapters/facades/game_service_facade.dart';
import 'package:arrow_maze_app/adapters/viewmodels/game_view_model.dart';
import 'package:arrow_maze_app/application/use_cases/check_victory_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/resolve_path_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/rotate_cell_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/submit_score_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/use_case.dart';
import 'package:arrow_maze_app/domain/entities/game_session.dart';
import 'package:arrow_maze_app/domain/services/path_resolution_service.dart';
import 'package:arrow_maze_app/domain/services/player_movement_service.dart';
import 'package:arrow_maze_app/domain/services/scoring_service.dart';
import 'package:arrow_maze_app/domain/services/scoring_strategy.dart';
import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:arrow_maze_app/domain/value_objects/traversal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../application/support.dart';

/// Caso de uso de carga stub: siempre devuelve la sesión preparada.
class _StubLoadLevel implements UseCase<LevelId, GameSession> {
  final GameSession Function() sessionFactory;
  _StubLoadLevel(this.sessionFactory);

  @override
  Future<GameSession> execute(LevelId input) async => sessionFactory();
}

void main() {
  late FakeScoreRepository scores;
  late FakePlayerRepository players;
  late List<String> sounds;

  /// Fachada con el dominio real detrás (solo la carga es stub): el VM se
  /// prueba contra la mecánica de juego verdadera.
  GameViewModel buildViewModel() {
    scores = FakeScoreRepository();
    players = FakePlayerRepository();
    sounds = [];
    final facade = GameServiceFacade(
      loadLevel: _StubLoadLevel(
        () => GameSession(level: buildLevel(), board: solvedBoard()),
      ),
      rotateCell: RotateCellUseCase(),
      resolvePath: ResolvePathUseCase(
        const PathResolutionService(PlayerMovementService()),
      ),
      checkVictory: CheckVictoryUseCase(
        ScoringService(const MovesAndTimeScoringStrategy()),
      ),
      submitScore: SubmitScoreUseCase(scores, players),
    );
    return GameViewModel(
      facade,
      playSound: (name) async => sounds.add(name),
      stepDelay: Duration.zero,
    );
  }

  group('GameViewModel', () {
    test('should_enter_playing_phase_when_level_loads', () async {
      // Arrange
      final vm = buildViewModel();
      addTearDown(vm.dispose);

      // Act
      await vm.loadAndStart(const LevelId('L1'));

      // Assert
      expect(vm.phase, GamePhase.playing);
      expect(vm.playerCellId, const CellId('a'));
      expect(vm.cells, isNotEmpty);
    });

    test('should_count_move_and_play_sound_when_arrow_rotated', () async {
      // Arrange
      final vm = buildViewModel();
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));

      // Act
      await vm.rotate(const CellId('a'));

      // Assert
      expect(vm.moveCount, 1);
      expect(sounds, contains('rotate'));
    });

    test('should_ignore_tap_when_cell_is_not_interactive', () async {
      // Arrange
      final vm = buildViewModel();
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));

      // Act: la salida no es rotable
      await vm.rotate(const CellId('e'));

      // Assert
      expect(vm.moveCount, 0);
    });

    test('should_reach_victory_and_submit_score_when_path_hits_exit',
        () async {
      // Arrange: el tablero resuelto ya apunta a la salida
      final vm = buildViewModel();
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));

      // Act
      await vm.go();

      // Assert: victoria, score persistido, progreso marcado, sonido de win
      expect(vm.phase, GamePhase.victory);
      expect(vm.lastOutcome, PathOutcome.reachedExit);
      expect(vm.finalScore, isNotNull);
      expect(scores.saved, hasLength(1));
      expect(players.marked, hasLength(1));
      expect(sounds, containsAllInOrder(['go', 'win']));
    });

    test('should_end_in_defeat_when_path_leaves_board', () async {
      // Arrange: rotar la flecha para que apunte a donde no hay arista
      final vm = buildViewModel();
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));
      await vm.rotate(const CellId('a')); // right → down (sin arista)

      // Act
      await vm.go();

      // Assert
      expect(vm.phase, GamePhase.defeat);
      expect(vm.finalScore, isNull);
      expect(scores.saved, isEmpty);
      expect(sounds, containsAllInOrder(['go', 'lose']));
    });

    test('should_animate_player_through_path_when_going', () async {
      // Arrange
      final vm = buildViewModel();
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));

      // Act
      await vm.go();

      // Assert: el personaje terminó en la salida y el rastro cubre el camino
      expect(vm.playerCellId, const CellId('e'));
      expect(vm.trail, [const CellId('a'), const CellId('e')]);
    });
  });
}
