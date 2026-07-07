import '../ports/i_logger.dart';
import '../use_cases/use_case.dart';

/// **Decorator** de logging: registra inicio, éxito (con duración) y fallo de
/// cualquier caso de uso sin modificarlo.
///
/// Es el aspecto de logging de la estrategia AOP del proyecto (sin librerías:
/// composición + polimorfismo, cap. 10 de van Deursen & Seemann). Se apila
/// libremente con los demás decoradores porque todos comparten [UseCase].
class LoggingUseCaseDecorator<Input, Output> implements UseCase<Input, Output> {
  final UseCase<Input, Output> _inner;
  final ILogger _logger;
  final String _name;

  LoggingUseCaseDecorator(this._inner, this._logger, {String? name})
      : _name = name ?? _inner.runtimeType.toString();

  @override
  Future<Output> execute(Input input) async {
    _logger.info('[$_name] inicio');
    final stopwatch = Stopwatch()..start();
    try {
      final result = await _inner.execute(input);
      _logger.info('[$_name] éxito (${stopwatch.elapsedMilliseconds} ms)');
      return result;
    } catch (error, stackTrace) {
      _logger.error(
        '[$_name] falló (${stopwatch.elapsedMilliseconds} ms)',
        error,
        stackTrace,
      );
      rethrow;
    }
  }
}
