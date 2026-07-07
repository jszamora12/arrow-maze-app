/// Puerto de logging de la capa de aplicación.
///
/// Los decoradores AOP dependen de esta abstracción y no de `print` ni de un
/// paquete concreto (DIP); la capa Framework decide el destino real
/// (consola en debug, nada en release, un servicio remoto, etc.).
abstract interface class ILogger {
  void info(String message);
  void error(String message, [Object? error, StackTrace? stackTrace]);
}
