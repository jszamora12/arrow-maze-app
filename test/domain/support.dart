// Shared test fixtures for the domain suite. Not a test file itself (no main).
import 'package:arrow_maze_app/domain/entities/cell.dart';
import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/domain/value_objects/position.dart';

ArrowCell arrow(String id, Direction direction, {int row = 0, int col = 0}) =>
    ArrowCell(CellId(id), Position(row, col), direction);

WallCell wall(String id, {int row = 0, int col = 0}) =>
    WallCell(CellId(id), Position(row, col));

EmptyCell empty(String id, {int row = 0, int col = 0}) =>
    EmptyCell(CellId(id), Position(row, col));

ExitCell exit(String id, {int row = 0, int col = 0}) =>
    ExitCell(CellId(id), Position(row, col));

CellId id(String value) => CellId(value);
