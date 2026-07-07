/// Base de las excepciones tipadas de la capa de aplicación.
///
/// Un ViewModel captura estos tipos (no `Object`) para decidir qué mostrar;
/// los errores no tipados se consideran defectos y llegan envueltos en
/// [UseCaseExecutionException] por el decorador de manejo de excepciones.
abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Se lanzó un caso de uso protegido sin una sesión activa.
class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Se requiere una sesión activa']);
}

/// Error inesperado durante la ejecución de un caso de uso; conserva la causa
/// original para diagnóstico sin exponerla a la UI.
class UseCaseExecutionException extends AppException {
  final Object? cause;
  final StackTrace? stackTrace;

  const UseCaseExecutionException(super.message, {this.cause, this.stackTrace});
}
