import '../exceptions/app_exception.dart';
import '../use_cases/use_case.dart';

/// **Decorator** de manejo de excepciones: centraliza reintentos y fallbacks
/// para que ni los casos de uso ni los ViewModels repitan try/catch.
///
/// Política:
/// - Las [AppException] se propagan intactas: son señales deliberadas
///   (autorización, validación) y reintentarlas no cambia el resultado.
/// - Cualquier otro error se reintenta hasta [maxRetries] veces (pensado para
///   fallos transitorios de IO); agotados los reintentos, se devuelve el
///   [fallback] si existe o se envuelve la causa en [UseCaseExecutionException].
class ExceptionHandlingUseCaseDecorator<Input, Output>
    implements UseCase<Input, Output> {
  final UseCase<Input, Output> _inner;
  final int maxRetries;
  final Output Function(Object error)? fallback;

  ExceptionHandlingUseCaseDecorator(
    this._inner, {
    this.maxRetries = 0,
    this.fallback,
  }) : assert(maxRetries >= 0);

  @override
  Future<Output> execute(Input input) async {
    var attempt = 0;
    while (true) {
      try {
        return await _inner.execute(input);
      } on AppException {
        rethrow;
      } catch (error, stackTrace) {
        if (attempt < maxRetries) {
          attempt++;
          continue;
        }
        final handler = fallback;
        if (handler != null) return handler(error);
        throw UseCaseExecutionException(
          'El caso de uso falló tras ${attempt + 1} intento(s)',
          cause: error,
          stackTrace: stackTrace,
        );
      }
    }
  }
}
