import 'package:arrow_maze_app/application/decorators/exception_handling_use_case_decorator.dart';
import 'package:arrow_maze_app/application/exceptions/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  group('ExceptionHandlingUseCaseDecorator', () {
    test('should_return_result_when_inner_succeeds', () async {
      // Arrange
      final decorated = ExceptionHandlingUseCaseDecorator(StubUseCase());

      // Act & Assert
      expect(await decorated.execute(5), 10);
    });

    test('should_retry_and_succeed_when_failure_is_transient', () async {
      // Arrange: falla 2 veces y luego funciona; se permiten 2 reintentos
      final inner = StubUseCase(failuresBeforeSuccess: 2);
      final decorated = ExceptionHandlingUseCaseDecorator(inner, maxRetries: 2);

      // Act
      final result = await decorated.execute(5);

      // Assert
      expect(result, 10);
      expect(inner.executions, 3); // 1 intento original + 2 reintentos
    });

    test('should_wrap_error_in_execution_exception_when_retries_exhausted',
        () async {
      // Arrange
      final inner = StubUseCase(failuresBeforeSuccess: 99);
      final decorated = ExceptionHandlingUseCaseDecorator(inner, maxRetries: 1);

      // Act
      final thrown = await decorated
          .execute(5)
          .then<Object?>((_) => null, onError: (Object e) => e);

      // Assert: conserva la causa original para diagnóstico
      expect(thrown, isA<UseCaseExecutionException>());
      expect((thrown as UseCaseExecutionException).cause, isA<StateError>());
      expect(inner.executions, 2);
    });

    test('should_return_fallback_when_inner_fails_and_fallback_is_given',
        () async {
      // Arrange
      final decorated = ExceptionHandlingUseCaseDecorator(
        StubUseCase(failuresBeforeSuccess: 99),
        fallback: (_) => -1,
      );

      // Act & Assert
      expect(await decorated.execute(5), -1);
    });

    test('should_rethrow_app_exception_without_retrying_when_inner_throws_one',
        () async {
      // Arrange: UnauthorizedException es una señal deliberada, no un fallo
      // transitorio — reintentar o degradar a fallback la ocultaría.
      final inner = StubUseCase(
        failuresBeforeSuccess: 99,
        errorFactory: () => const UnauthorizedException(),
      );
      final decorated = ExceptionHandlingUseCaseDecorator(
        inner,
        maxRetries: 3,
        fallback: (_) => -1,
      );

      // Act & Assert
      await expectLater(
        decorated.execute(5),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(inner.executions, 1); // sin reintentos
    });
  });
}
