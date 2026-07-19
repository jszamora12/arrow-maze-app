import 'package:arrow_maze_app/adapters/repositories/level_repository_impl.dart';
import 'package:arrow_maze_app/domain/value_objects/level_id.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('LevelRepositoryImpl', () {
    test('should_fetch_remote_and_cache_when_backend_responds', () async {
      // Arrange
      final remote = FakeLevelRemote(levels: [levelData(id: 'L2', number: 2), levelData()]);
      final local = FakeLevelLocal();
      final repo = LevelRepositoryImpl(remote, local);

      // Act
      final levels = await repo.getAll();

      // Assert: catálogo ordenado por número y caché actualizada
      expect(levels.map((l) => l.number).toList(), [1, 2]);
      expect(local.stored, hasLength(2));
    });

    test('should_preserve_bundled_cube_levels_when_backend_lacks_them',
        () async {
      // Arrange: el backend solo sirve niveles planos; la caché local trae
      // además un nivel de cubo empaquetado que el catálogo remoto no conoce.
      final remote = FakeLevelRemote(levels: [levelData(id: 'level-01', number: 1)]);
      final local = FakeLevelLocal()
        ..stored = [
          levelData(id: 'level-01', number: 1),
          levelData(id: 'cube-01', number: 21),
        ];
      final repo = LevelRepositoryImpl(remote, local);

      // Act
      final levels = await repo.getAll();

      // Assert: el nivel de cubo sobrevive al refresco y queda persistido.
      expect(levels.map((l) => l.id.value), containsAll(['level-01', 'cube-01']));
      expect(local.stored.map((l) => l.id), containsAll(['level-01', 'cube-01']));
    });

    test('should_serve_local_cache_when_remote_fails', () async {
      // Arrange: sin red, con caché sembrada
      final remote = FakeLevelRemote(failing: true);
      final local = FakeLevelLocal()..stored = [levelData()];
      final repo = LevelRepositoryImpl(remote, local);

      // Act
      final levels = await repo.getAll();

      // Assert: offline-first, sin propagar la excepción de red
      expect(levels, hasLength(1));
      expect(levels.single.id.value, 'L1');
    });

    test('should_serve_local_cache_when_remote_catalog_is_empty', () async {
      // Arrange: backend recién desplegado sin niveles; los assets locales mandan
      final remote = FakeLevelRemote(levels: []);
      final local = FakeLevelLocal()..stored = [levelData()];
      final repo = LevelRepositoryImpl(remote, local);

      // Act & Assert
      expect(await repo.getAll(), hasLength(1));
    });

    test('should_return_null_when_level_id_is_unknown', () async {
      final repo = LevelRepositoryImpl(FakeLevelRemote(), FakeLevelLocal());

      expect(await repo.getById(const LevelId('nope')), isNull);
    });

    test('should_return_layout_json_when_level_exists', () async {
      // Arrange
      final repo = LevelRepositoryImpl(
        FakeLevelRemote(levels: [levelData()]),
        FakeLevelLocal(),
      );

      // Act & Assert
      expect(await repo.getLayoutJson(const LevelId('L1')), sampleLayoutJson);
    });

    test('should_throw_state_error_when_layout_is_missing', () async {
      final repo = LevelRepositoryImpl(FakeLevelRemote(), FakeLevelLocal());

      await expectLater(
        repo.getLayoutJson(const LevelId('nope')),
        throwsStateError,
      );
    });
  });
}
