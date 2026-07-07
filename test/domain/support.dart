// Fixtures compartidos para la suite de dominio. No es un archivo de test.
import 'package:arrow_maze_app/domain/entities/arrow.dart';
import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/entities/board_group.dart';
import 'package:arrow_maze_app/domain/entities/cell.dart';
import 'package:arrow_maze_app/domain/entities/game_session.dart';
import 'package:arrow_maze_app/domain/entities/level.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/domain/value_objects/board_id.dart';
import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:arrow_maze_app/domain/value_objects/difficulty.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/level_config.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';

FloorCell floor(int row, int col) =>
    FloorCell(CellId('t-$row-$col'), Position(row, col));

WallCell wall(int row, int col) =>
    WallCell(CellId('t-$row-$col'), Position(row, col));

Arrow arrow(
  String id,
  Direction direction,
  List<(int, int)> body, {
  int colorIndex = 0,
}) =>
    Arrow(
      id: ArrowId(id),
      body: [for (final (r, c) in body) Position(r, c)],
      direction: direction,
      colorIndex: colorIndex,
    );

/// Cuadrícula completa de suelo rows×cols como raíz del Composite.
BoardGroup floorGrid(int rows, int cols) => BoardGroup('grid', [
      for (var r = 0; r < rows; r++)
        for (var c = 0; c < cols; c++) floor(r, c),
    ]);

/// Tablero rows×cols de suelo con las [arrows] dadas.
Board gridBoard(int rows, int cols, List<Arrow> arrows) => Board(
      id: const BoardId('b'),
      root: floorGrid(rows, cols),
      arrows: arrows,
    );

Level buildLevel({
  String id = 'L1',
  int number = 1,
  Difficulty difficulty = Difficulty.easy,
  int moveLimit = 5,
}) =>
    Level(
      id: LevelId(id),
      number: number,
      difficulty: difficulty,
      boardId: const BoardId('b'),
      config: LevelConfig(moveLimit: moveLimit, basePoints: 1000),
    );

/// Tablero 3x3 con una sola flecha en (1,1) apuntando a la derecha:
/// un disparo la despeja.
Board singleArrowBoard() => gridBoard(3, 3, [
      arrow('a1', Direction.right, [(1, 1)]),
    ]);

/// Tablero 3x3 donde a1 (→) está bloqueada por a2 (vertical en la columna 2):
/// hay que despejar a2 primero. Orden válido: a2, a1.
Board tangledBoard() => gridBoard(3, 3, [
      arrow('a1', Direction.right, [(1, 0)]),
      arrow('a2', Direction.up, [(2, 2), (1, 2)]),
    ]);

/// Sesión en estado Jugando sobre [board] (o [tangledBoard] por defecto).
GameSession playingSession({Board? board, int moveLimit = 5}) {
  final session = GameSession(
    level: buildLevel(moveLimit: moveLimit),
    board: board ?? tangledBoard(),
  );
  session.begin();
  return session;
}
