import 'package:arrow_maze_app/application/decorators/authorized_use_case_decorator.dart';
import 'package:arrow_maze_app/application/decorators/exception_handling_use_case_decorator.dart';
import 'package:arrow_maze_app/application/decorators/logging_use_case_decorator.dart';
import 'package:arrow_maze_app/application/exceptions/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  group('AuthorizedUseCaseDecorator', () {
    test('should_delegate_to_inner_when_session_is_active', () async {
      // Arrange
      final inner = StubUseCase();
      final decorated = AuthorizedUseCaseDecorator(
        inner,
        FakeSessionProvider(authenticated: true),
      );

      // Act & Assert
      expect(await decorated.execute(5), 10);
      expect(inner.executions, 1);
    });

    test('should_throw_unauthorized_without_running_inner_when_no_session',
        () async {
      // Arrange
      final inner = StubUseCase();
      final decorated = AuthorizedUseCaseDecorator(
        inner,
        FakeSessionProvider(authenticated: false),
      );

      // Act & Assert
      await expectLater(
        decorated.execute(5),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(inner.executions, 0); // el caso de uso protegido nunca corrió
    });

    test('should_compose_with_other_decorators_when_stacked', () async {
      // Arrange: pila completa logging → excepciones → autorización → caso de uso,
      // como quedará armada en el contenedor de DI.
      final logger = InMemoryLogger();
      final decorated = LoggingUseCaseDecorator(
        ExceptionHandlingUseCaseDecorator(
          AuthorizedUseCaseDecorator(
            StubUseCase(),
            FakeSessionProvider(authenticated: false),
          ),
        ),
        logger,
        name: 'Protected',
      );

      // Act & Assert: la UnauthorizedException atraviesa la pila sin ser
      // envuelta ni reintentada, y el fallo queda registrado en el log.
      await expectLater(
        decorated.execute(5),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(logger.errors.single, contains('[Protected] falló'));
    });
  });
}
