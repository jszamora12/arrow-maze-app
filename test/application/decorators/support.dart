// Fakes compartidos para los tests de los decoradores AOP.
import 'package:arrow_maze_app/application/ports/i_logger.dart';
import 'package:arrow_maze_app/application/ports/i_session_provider.dart';
import 'package:arrow_maze_app/application/use_cases/use_case.dart';

/// Caso de uso configurable: puede fallar N veces antes de tener éxito,
/// y registra cuántas veces se ejecutó.
class StubUseCase implements UseCase<int, int> {
  int executions = 0;
  int failuresBeforeSuccess;
  Object Function() errorFactory;

  StubUseCase({
    this.failuresBeforeSuccess = 0,
    Object Function()? errorFactory,
  }) : errorFactory = errorFactory ?? (() => StateError('fallo transitorio'));

  @override
  Future<int> execute(int input) async {
    executions++;
    if (executions <= failuresBeforeSuccess) throw errorFactory();
    return input * 2;
  }
}

/// Logger en memoria: acumula mensajes para poder afirmar sobre ellos.
class InMemoryLogger implements ILogger {
  final List<String> infos = [];
  final List<String> errors = [];

  @override
  void info(String message) => infos.add(message);

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      errors.add(message);
}

/// Sesión falsa controlable desde el test.
class FakeSessionProvider implements ISessionProvider {
  final bool authenticated;
  final String? token;

  FakeSessionProvider({required this.authenticated, this.token});

  @override
  Future<bool> isAuthenticated() async => authenticated;

  @override
  Future<String?> authToken() async => token;

  @override
  Future<String?> get currentUsername async => authenticated ? 'player' : null;
}
