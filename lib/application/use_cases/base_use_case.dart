import 'use_case.dart';

/// Marcador para casos de uso que no reciben parámetros de entrada.
class NoParams {
  const NoParams();
}

/// **Template Method** de la capa de aplicación (Clean Mobile Architecture,
/// Efthymiou): define el esqueleto invariante de ejecución de un caso de uso.
///
/// [execute] es el método plantilla y no debe sobreescribirse: primero corre el
/// hook [validate] (precondiciones de la entrada) y luego el paso variable [run]
/// (la lógica concreta). Centralizar el andamiaje en la clase base evita repetirlo
/// en cada caso de uso y deja un único punto de extensión donde la capa AOP
/// (Fase 5) envuelve la ejecución mediante decoradores (principio OCP).
abstract class BaseUseCase<Input, Output> implements UseCase<Input, Output> {
  /// Método plantilla. No sobreescribir: valida y luego ejecuta.
  @override
  Future<Output> execute(Input input) async {
    await validate(input);
    return run(input);
  }

  /// Hook opcional de validación previa. Por defecto no hace nada; las subclases
  /// lo sobreescriben cuando una precondición de la entrada debe fallar pronto.
  Future<void> validate(Input input) async {}

  /// Paso variable obligatorio: la lógica específica del caso de uso.
  Future<Output> run(Input input);
}
