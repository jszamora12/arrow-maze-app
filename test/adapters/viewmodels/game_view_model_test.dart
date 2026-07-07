import 'package:arrow_maze_app/adapters/facades/game_service_facade.dart';
import 'package:arrow_maze_app/adapters/viewmodels/game_view_model.dart';
import 'package:arrow_maze_app/application/use_cases/fire_arrow_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/rotate_arrow_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/submit_score_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/use_case.dart';
import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:arrow_maze_app/domain/entities/game_session.dart';
import 'package:arrow_maze_app/domain/services/scoring_service.dart';
import 'package:arrow_maze_app/domain/services/scoring_strategy.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';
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
  GameViewModel buildViewModel({Board Function()? board, int moveLimit = 5}) {
    scores = FakeScoreRepository();
    players = FakePlayerRepository();
    sounds = [];
    final facade = GameServiceFacade(
      loadLevel: _StubLoadLevel(
        () => GameSession(
          level: buildLevel(moveLimit: moveLimit),
          board: (board ?? tangledBoard)(),
        ),
      ),
      fireArrow:
          FireArrowUseCase(ScoringService(const MovesAndTimeScoringStrategy())),
      rotateArrow: RotateArrowUseCase(),
      submitScore: SubmitScoreUseCase(scores, players),
    );
    return GameViewModel(
      facade,
      playSound: (name) async => sounds.add(name),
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
      expect(vm.remainingArrows, 2);
      expect(vm.movesRemaining, 5);
      expect(vm.tiles, isNotEmpty);
    });

    test('should_clear_arrow_and_play_sound_when_tap_fires_out', () async {
      // Arrange
      final vm = buildViewModel();
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));

      // Act: tap sobre el cuerpo de a2 (columna 2), que tiene salida libre
      await vm.fireAt(const Position(2, 2));

      // Assert
      expect(vm.remainingArrows, 1);
      expect(vm.movesRemaining, 4);
      expect(sounds, contains('go'));
    });

    test('should_flash_blocked_arrow_and_spend_move_when_shot_fails',
        () async {
      // Arrange
      final vm = buildViewModel();
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));

      // Act: a1 está bloqueada por a2
      await vm.fireAt(const Position(1, 0));

      // Assert: gastó movimiento, nada se despejó, destello activo
      expect(vm.remainingArrows, 2);
      expect(vm.movesRemaining, 4);
      expect(vm.blockedArrowId, isNotNull);
      expect(sounds, isNot(contains('go')));
    });

    test('should_ignore_tap_when_cell_has_no_arrow', () async {
      // Arrange
      final vm = buildViewModel();
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));

      // Act: (0,0) es suelo vacío
      await vm.fireAt(const Position(0, 0));

      // Assert: un toque al aire no gasta presupuesto
      expect(vm.movesRemaining, 5);
    });

    test('should_reach_victory_and_submit_score_when_board_clears', () async {
      // Arrange
      final vm = buildViewModel();
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));

      // Act: orden correcto de despeje
      await vm.fireAt(const Position(2, 2)); // a2 sale
      await vm.fireAt(const Position(1, 0)); // a1 ahora sale

      // Assert
      expect(vm.phase, GamePhase.victory);
      expect(vm.finalScore, isNotNull);
      expect(scores.saved, hasLength(1));
      expect(players.marked, hasLength(1));
      expect(sounds, contains('win'));
    });

    test('should_end_in_defeat_when_budget_runs_out', () async {
      // Arrange: presupuesto de 1 movimiento
      final vm = buildViewModel(moveLimit: 1);
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));

      // Act: gastarlo en un choque
      await vm.fireAt(const Position(1, 0));

      // Assert
      expect(vm.phase, GamePhase.defeat);
      expect(vm.finalScore, isNull);
      expect(scores.saved, isEmpty);
      expect(sounds, contains('lose'));
    });

    test('should_rotate_arrow_with_penance_when_long_pressed', () async {
      // Arrange
      final vm = buildViewModel();
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));
      final before =
          vm.session!.board.arrowAt(const Position(1, 0))!.direction;

      // Act
      await vm.rotateAt(const Position(1, 0));

      // Assert: rotó y gastó un movimiento (la penitencia)
      expect(
        vm.session!.board.arrowAt(const Position(1, 0))!.direction,
        before.clockwise,
      );
      expect(vm.movesRemaining, 4);
      expect(sounds, contains('rotate'));
    });

    test('should_win_by_rotating_a_stuck_arrow_when_wall_blocks_it',
        () async {
      // Arrange: flecha apuntando a una pared — disparar directo es choque
      // seguro; rotar la punta (con penitencia) la salva
      final vm = buildViewModel(
        board: () => Board(
          id: const BoardId('b'),
          root: BoardGroup('g', [wall(0, 0), floor(0, 1), floor(0, 2)]),
          arrows: [
            arrow('a1', Direction.left, [(0, 1)]),
          ],
        ),
        moveLimit: 3,
      );
      addTearDown(vm.dispose);
      await vm.loadAndStart(const LevelId('L1'));

      // Act: left (pared) → up (libre), y disparar
      await vm.rotateAt(const Position(0, 1));
      await vm.fireAt(const Position(0, 1));

      // Assert: victoria con 2 movimientos (1 de penitencia + 1 disparo)
      expect(vm.phase, GamePhase.victory);
      expect(vm.finalScore!.moves, 2);
    });
  });
}
