import 'package:arrow_maze_app/application/use_cases/resolve_path_use_case.dart';
import 'package:arrow_maze_app/domain/services/path_resolution_service.dart';
import 'package:arrow_maze_app/domain/services/player_movement_service.dart';
import 'package:arrow_maze_app/domain/value_objects/traversal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  group('ResolvePathUseCase', () {
    test('should_return_victory_when_arrows_lead_to_exit', () async {
      // Arrange: solvedBoard tiene a(→) e con arista a→e.
      final session = playingSession();
      final useCase = ResolvePathUseCase(
        const PathResolutionService(PlayerMovementService()),
      );

      // Act
      final result = await useCase.execute(session);

      // Assert
      expect(result.outcome, PathOutcome.reachedExit);
      expect(result.isVictory, isTrue);
      expect(result.path, [cid('a'), cid('e')]);
    });
  });
}
