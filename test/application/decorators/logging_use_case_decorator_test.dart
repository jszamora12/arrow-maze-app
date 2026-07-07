import 'package:arrow_maze_app/application/decorators/logging_use_case_decorator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  group('LoggingUseCaseDecorator', () {
    test('should_log_start_and_success_when_inner_succeeds', () async {
      // Arrange
      final logger = InMemoryLogger();
      final decorated = LoggingUseCaseDecorator(
        StubUseCase(),
        logger,
        name: 'Doubler',
      );

      // Act
      final result = await decorated.execute(21);

      // Assert
      expect(result, 42); // el resultado pasa intacto a través del decorador
      expect(logger.infos, hasLength(2));
      expect(logger.infos.first, contains('[Doubler] inicio'));
      expect(logger.infos.last, contains('[Doubler] éxito'));
      expect(logger.errors, isEmpty);
    });

    test('should_log_error_and_rethrow_when_inner_fails', () async {
      // Arrange
      final logger = InMemoryLogger();
      final decorated = LoggingUseCaseDecorator(
        StubUseCase(failuresBeforeSuccess: 99),
        logger,
        name: 'Doubler',
      );

      // Act & Assert
      await expectLater(decorated.execute(1), throwsStateError);
      expect(logger.errors, hasLength(1));
      expect(logger.errors.single, contains('[Doubler] falló'));
    });

    test('should_use_inner_runtime_type_when_no_name_given', () async {
      // Arrange
      final logger = InMemoryLogger();
      final decorated = LoggingUseCaseDecorator(StubUseCase(), logger);

      // Act
      await decorated.execute(1);

      // Assert
      expect(logger.infos.first, contains('StubUseCase'));
    });
  });
}
