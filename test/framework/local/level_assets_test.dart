import 'dart:convert';
import 'dart:io';

import 'package:arrow_maze_app/adapters/mappers/level_mapper.dart';
import 'package:arrow_maze_app/domain/builders/board_from_json_director.dart';
import 'package:arrow_maze_app/domain/builders/json_board_builder.dart';
import 'package:arrow_maze_app/domain/factories/cell_factory.dart';
import 'package:arrow_maze_app/domain/value_objects/cell_id.dart';
import 'package:arrow_maze_app/domain/value_objects/direction.dart';
import 'package:arrow_maze_app/framework/local/asset_level_seeder.dart';
import 'package:flutter_test/flutter_test.dart';

/// Valida los 15 niveles empaquetados: que parsean, que construyen un tablero
/// válido y que son resolubles (existe un camino de celdas transitables desde
/// el inicio hasta la salida; como toda celda de camino es una flecha rotable,
/// alcanzabilidad implica resolubilidad).
void main() {
  final files = List.generate(
    AssetLevelSeeder.levelCount,
    (i) => File('assets/levels/level_${(i + 1).toString().padLeft(2, '0')}.json'),
  );

  test('should_have_15_level_asset_files_when_packaged', () {
    for (final file in files) {
      expect(file.existsSync(), isTrue, reason: '${file.path} no existe');
    }
  });

  for (final file in files) {
    test('should_build_solvable_board_when_loading_${file.uri.pathSegments.last}',
        () {
      // Arrange
      final raw = file.readAsStringSync();
      final data = AssetLevelSeeder.parseAssetLevel(raw);

      // Act: mapear a dominio y construir el tablero real
      final level = LevelMapper.toDomain(data);
      final board = BoardFromJsonDirector(
        JsonBoardBuilder(const CellFactoryProvider()),
      ).construct(data.layoutJson);

      // Assert: metadata coherente
      expect(level.number, inInclusiveRange(1, 15));
      expect(level.config.parMoves, greaterThan(0));
      expect(board.cells.where((c) => c.isExit), hasLength(1));

      // Assert: la salida es alcanzable desde el inicio vía celdas transitables
      final visited = <CellId>{};
      final queue = [board.startCellId];
      var reachedExit = false;
      while (queue.isNotEmpty) {
        final current = queue.removeAt(0);
        if (!visited.add(current)) continue;
        final cell = board.cellById(current);
        if (cell.isExit) {
          reachedExit = true;
          break;
        }
        for (final direction in Direction.values) {
          final next = board.neighbor(current, direction);
          if (next != null && next.isTraversable && !visited.contains(next.id)) {
            queue.add(next.id);
          }
        }
      }
      expect(reachedExit, isTrue, reason: '${file.path} no es resoluble');
    });
  }

  test('should_parse_layout_as_valid_json_string_when_seeding', () {
    // El contrato interno transporta el layout como cadena JSON
    final data = AssetLevelSeeder.parseAssetLevel(files.first.readAsStringSync());

    final decoded = jsonDecode(data.layoutJson) as Map<String, dynamic>;
    expect(decoded['startCellId'], isNotNull);
    expect(decoded['cells'], isA<List<dynamic>>());
    expect(decoded['edges'], isA<List<dynamic>>());
  });
}
