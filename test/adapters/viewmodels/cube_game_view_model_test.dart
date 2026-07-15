import 'package:arrow_maze_app/adapters/facades/game_service_facade.dart';
import 'package:arrow_maze_app/adapters/viewmodels/cube_game_view_model.dart';
import 'package:arrow_maze_app/application/use_cases/fire_arrow_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/rotate_arrow_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/submit_score_use_case.dart';
import 'package:arrow_maze_app/application/use_cases/use_case.dart';
import 'package:arrow_maze_app/domain/cube/cube_arrow.dart';
import 'package:arrow_maze_app/domain/cube/cube_face.dart';
import 'package:arrow_maze_app/domain/cube/cube_surface.dart';
import 'package:arrow_maze_app/domain/cube/face_coord.dart';
import 'package:arrow_maze_app/domain/cube/surface_board.dart';
import 'package:arrow_maze_app/domain/entities/game_session.dart';
import 'package:arrow_maze_app/domain/entities/level.dart';
import 'package:arrow_maze_app/domain/services/scoring_service.dart';
import 'package:arrow_maze_app/domain/services/scoring_strategy.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/difficulty.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/level_config.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../application/support.dart';

/// Caso de uso de carga stub: siempre devuelve la sesión de cubo preparada.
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

  CubeArrow arrow(String id, List<FaceCoord> body, Direction dir) =>
      CubeArrow(id: ArrowId(id), body: body, direction: dir);

  GameSession cubeSession(List<CubeArrow> arrows,
      {Set<FaceCoord> walls = const {}, int moveLimit = 10}) {
    final board = SurfaceBoard(
      id: const BoardId('t'),
      surface: const CubeSurface(5),
      walls: walls,
      arrows: arrows,
    );
    final level = Level(
      id: const LevelId('t'),
      number: 21,
      difficulty: Difficulty.medium,
      boardId: const BoardId('t'),
      config: LevelConfig(moveLimit: moveLimit, basePoints: 1000),
      is3d: true,
    );
    return GameSession(level: level, board: board);
  }

  CubeGameViewModel buildViewModel(GameSession Function() sessionFactory) {
    scores = FakeScoreRepository();
    players = FakePlayerRepository();
    sounds = [];
    final facade = GameServiceFacade(
      loadLevel: _StubLoadLevel(sessionFactory),
      fireArrow:
          FireArrowUseCase(ScoringService(const MovesAndTimeScoringStrategy())),
      rotateArrow: RotateArrowUseCase(),
      submitScore: SubmitScoreUseCase(scores, players),
    );
    return CubeGameViewModel(
      facade,
      playSound: (name) async => sounds.add(name),
      playHaptic: (name) async {},
      flightDuration: Duration.zero,
    );
  }

  test('should_enter_playing_phase_when_level_loads', () async {
    final vm = buildViewModel(() => cubeSession([
          arrow('a1', const [
            FaceCoord(CubeFace.front, 2, 2),
            FaceCoord(CubeFace.front, 2, 3),
          ], Direction.right),
        ]));
    addTearDown(vm.dispose);

    await vm.loadAndStart(const LevelId('t'));

    expect(vm.phase, CubeGamePhase.playing);
    expect(vm.remainingArrows, 1);
    expect(vm.movesRemaining, 10);
  });

  test('should_clear_arrow_and_play_sound_when_tap_fires_out', () async {
    final vm = buildViewModel(() => cubeSession([
          arrow('a1', const [
            FaceCoord(CubeFace.front, 2, 2),
            FaceCoord(CubeFace.front, 2, 3),
          ], Direction.right),
          arrow('a2', const [FaceCoord(CubeFace.back, 2, 2)], Direction.right),
        ]));
    addTearDown(vm.dispose);
    await vm.loadAndStart(const LevelId('t'));

    await vm.fireAt(const FaceCoord(CubeFace.front, 2, 3));

    expect(vm.remainingArrows, 1);
    expect(vm.movesRemaining, 9);
    expect(sounds, contains('excite'));
    expect(vm.phase, CubeGamePhase.playing);
  });

  test('should_flash_blocked_arrow_and_spend_move_when_shot_fails', () async {
    final vm = buildViewModel(() => cubeSession(
          [arrow('a', const [FaceCoord(CubeFace.front, 2, 1)], Direction.right)],
          walls: {const FaceCoord(CubeFace.front, 2, 3)},
        ));
    addTearDown(vm.dispose);
    await vm.loadAndStart(const LevelId('t'));

    await vm.fireAt(const FaceCoord(CubeFace.front, 2, 1));

    expect(vm.remainingArrows, 1);
    expect(vm.movesRemaining, 9);
    expect(vm.blockedArrowId, const ArrowId('a'));
    expect(sounds, contains('blocked'));
  });

  test('should_win_and_submit_score_when_last_arrow_cleared', () async {
    final vm = buildViewModel(() => cubeSession([
          arrow('a1', const [FaceCoord(CubeFace.front, 2, 3)], Direction.right),
        ]));
    addTearDown(vm.dispose);
    await vm.loadAndStart(const LevelId('t'));

    await vm.fireAt(const FaceCoord(CubeFace.front, 2, 3));

    expect(vm.phase, CubeGamePhase.victory);
    expect(vm.finalScore, isNotNull);
    expect(scores.saved, isNotEmpty);
  });

  test('should_ignore_tap_when_cell_has_no_arrow', () async {
    final vm = buildViewModel(() => cubeSession([
          arrow('a', const [FaceCoord(CubeFace.front, 2, 1)], Direction.right),
        ]));
    addTearDown(vm.dispose);
    await vm.loadAndStart(const LevelId('t'));

    await vm.fireAt(const FaceCoord(CubeFace.back, 0, 0));

    expect(vm.remainingArrows, 1);
    expect(vm.movesRemaining, 10);
  });

  test('should_clamp_zoom_and_rotate_camera', () async {
    final vm = buildViewModel(() => cubeSession([
          arrow('a', const [FaceCoord(CubeFace.front, 0, 0)], Direction.right),
        ]));
    addTearDown(vm.dispose);
    await vm.loadAndStart(const LevelId('t'));

    for (var i = 0; i < 20; i++) {
      vm.zoomIn();
    }
    expect(vm.zoom, lessThanOrEqualTo(2.5));

    final beforeY = vm.rotY;
    vm.rotateBy(100, 0);
    expect(vm.rotY, isNot(beforeY));
  });
}
