import 'package:arrow_maze_app/adapters/viewmodels/cube_game_view_model.dart';
import 'package:arrow_maze_app/domain/cube/cube_arrow.dart';
import 'package:arrow_maze_app/domain/cube/cube_face.dart';
import 'package:arrow_maze_app/domain/cube/cube_surface.dart';
import 'package:arrow_maze_app/domain/cube/face_coord.dart';
import 'package:arrow_maze_app/domain/cube/surface_board.dart';
import 'package:arrow_maze_app/domain/entities/game_session.dart';
import 'package:arrow_maze_app/domain/entities/level.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/difficulty.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/level_config.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fase 3 — el ViewModel del cubo jugable dispara sobre la superficie a través
/// de la sesión real (ejercita la costura PlayableBoard/FiringService de F2).
void main() {
  GameSession sessionWith(List<CubeArrow> arrows,
      {Set<FaceCoord> walls = const {}}) {
    final board = SurfaceBoard(
      id: const BoardId('t'),
      surface: const CubeSurface(5),
      walls: walls,
      arrows: arrows,
    );
    final level = Level(
      id: const LevelId('t'),
      number: 0,
      difficulty: Difficulty.easy,
      boardId: const BoardId('t'),
      config: const LevelConfig(moveLimit: 10, basePoints: 100),
    );
    return GameSession(level: level, board: board);
  }

  CubeArrow arrow(String id, List<FaceCoord> body, Direction dir) =>
      CubeArrow(id: ArrowId(id), body: body, direction: dir);

  test('should_clear_arrow_when_tapped_with_free_path', () {
    final a1 = arrow('a1', const [
      FaceCoord(CubeFace.front, 2, 2),
      FaceCoord(CubeFace.front, 2, 3),
    ], Direction.right);
    final vm = CubeGameViewModel(sessionWith([a1]));
    addTearDown(vm.dispose);

    expect(vm.remainingArrows, 1);
    vm.fireAt(const FaceCoord(CubeFace.front, 2, 3));
    expect(vm.remainingArrows, 0);
    expect(vm.isCleared, isTrue);
  });

  test('should_start_flight_animation_when_arrow_cleared', () {
    final a1 = arrow('a1', const [FaceCoord(CubeFace.front, 2, 3)], Direction.right);
    final vm = CubeGameViewModel(sessionWith([a1]));
    addTearDown(vm.dispose);

    // La flecha se retira del tablero y arranca su animación de despegue.
    vm.fireAt(const FaceCoord(CubeFace.front, 2, 3));
    expect(vm.remainingArrows, 0);
    expect(vm.flyingArrow?.id, const ArrowId('a1'));
  });

  test('should_flash_and_keep_arrow_when_blocked', () {
    final a = arrow('a', const [FaceCoord(CubeFace.front, 2, 1)], Direction.right);
    final vm = CubeGameViewModel(
      sessionWith([a], walls: {const FaceCoord(CubeFace.front, 2, 3)}),
    );
    addTearDown(vm.dispose);

    vm.fireAt(const FaceCoord(CubeFace.front, 2, 1));
    expect(vm.remainingArrows, 1);
    expect(vm.blockedArrowId, const ArrowId('a'));
  });

  test('should_ignore_taps_on_empty_cells', () {
    final a = arrow('a', const [FaceCoord(CubeFace.front, 2, 1)], Direction.right);
    final vm = CubeGameViewModel(sessionWith([a]));
    addTearDown(vm.dispose);

    vm.fireAt(const FaceCoord(CubeFace.back, 0, 0));
    expect(vm.remainingArrows, 1);
    expect(vm.movesUsed, 0);
  });

  test('should_clamp_zoom_between_bounds', () {
    final vm = CubeGameViewModel(sessionWith([
      arrow('a', const [FaceCoord(CubeFace.front, 0, 0)], Direction.right),
    ]));
    addTearDown(vm.dispose);

    for (var i = 0; i < 20; i++) {
      vm.zoomIn();
    }
    expect(vm.zoom, lessThanOrEqualTo(2.5));
    for (var i = 0; i < 40; i++) {
      vm.zoomOut();
    }
    expect(vm.zoom, greaterThanOrEqualTo(0.6));
  });

  test('should_rotate_camera_on_drag', () {
    final vm = CubeGameViewModel(sessionWith([
      arrow('a', const [FaceCoord(CubeFace.front, 0, 0)], Direction.right),
    ]));
    addTearDown(vm.dispose);

    final beforeY = vm.rotY;
    vm.rotateBy(100, 0);
    expect(vm.rotY, isNot(beforeY));
  });
}
