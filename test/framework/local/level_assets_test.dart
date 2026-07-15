import 'dart:convert';
import 'dart:io';

import 'package:arrow_maze_app/adapters/mappers/level_mapper.dart';
import 'package:arrow_maze_app/domain/builders/board_from_json_director.dart';
import 'package:arrow_maze_app/domain/builders/json_board_builder.dart';
import 'package:arrow_maze_app/domain/cube/surface_board.dart';
import 'package:arrow_maze_app/domain/entities/board.dart';
import 'package:arrow_maze_app/domain/factories/cell_factory.dart';
import 'package:arrow_maze_app/domain/value_objects/arrow_id.dart';
import 'package:arrow_maze_app/framework/local/asset_level_seeder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../solver_support.dart';

/// Valida todos los niveles empaquetados (2D y 3D): que parsean, que construyen
/// un tablero válido (invariantes del agregado) y que existe un orden de disparo
/// que los despeja dentro del presupuesto de movimientos.
void main() {
  final files = List.generate(
    AssetLevelSeeder.levelCount,
    (i) => File('assets/levels/level_${(i + 1).toString().padLeft(2, '0')}.json'),
  );

  test('should_have_all_level_asset_files_when_packaged', () {
    for (final file in files) {
      expect(file.existsSync(), isTrue, reason: '${file.path} no existe');
    }
  });

  for (final file in files) {
    test('should_build_solvable_puzzle_when_loading_${file.uri.pathSegments.last}',
        () {
      // Arrange
      final raw = file.readAsStringSync();
      final data = AssetLevelSeeder.parseAssetLevel(raw);

      // Act: mapear a dominio y construir el tablero real (plano o cubo).
      final level = LevelMapper.toDomain(data);
      final board = BoardFromJsonDirector(
        JsonBoardBuilder(const CellFactoryProvider()),
      ).construct(data.layoutJson);

      // Assert: metadata coherente
      expect(level.number, inInclusiveRange(1, AssetLevelSeeder.levelCount));
      expect(board.remainingArrows, greaterThan(0));

      // Assert: existe un orden de despeje y cabe en el presupuesto. La física
      // de resolución depende de la geometría del tablero.
      final List<ArrowId>? order = board is SurfaceBoard
          ? solveCubeClearingOrder(board)
          : solveClearingOrder(board as Board);
      expect(order, isNotNull, reason: '${file.path} no es resoluble');
      expect(
        order!.length,
        lessThanOrEqualTo(level.config.moveLimit),
        reason: 'el juego perfecto no cabe en el presupuesto de ${file.path}',
      );
    });
  }

  test('should_parse_layout_as_valid_json_string_when_seeding', () {
    // El contrato interno transporta el layout como cadena JSON.
    final data =
        AssetLevelSeeder.parseAssetLevel(files.first.readAsStringSync());

    final decoded = jsonDecode(data.layoutJson) as Map<String, dynamic>;
    expect(decoded['arrows'], isA<List<dynamic>>());
  });
}
