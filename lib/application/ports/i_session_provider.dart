/// Puerto de sesión de usuario para el aspecto de autorización.
///
/// Abstrae de dónde sale la sesión (token JWT guardado en Hive, memoria,
/// etc.) para que [AuthorizedUseCaseDecorator] pueda proteger casos de uso
/// sin conocer el mecanismo de autenticación (DIP).
abstract interface class ISessionProvider {
  /// `true` si hay una sesión activa válida.
  Future<bool> isAuthenticated();

  /// El token de la sesión actual, o `null` si no hay sesión.
  Future<String?> authToken();

  /// Extrae el nombre de usuario de la sesión actual, si la hay.
  Future<String?> get currentUsername;
}
