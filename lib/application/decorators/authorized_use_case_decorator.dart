import '../exceptions/app_exception.dart';
import '../ports/i_session_provider.dart';
import '../use_cases/use_case.dart';

/// **Decorator** de autorización: exige una sesión activa antes de delegar en
/// el caso de uso protegido (p. ej. enviar puntuación o sincronizar progreso).
///
/// Si no hay sesión lanza [UnauthorizedException] sin llegar a ejecutar el
/// caso de uso interno; el ViewModel la captura y redirige al login. Es el
/// espejo en la app del JwtAuthGuard del backend.
class AuthorizedUseCaseDecorator<Input, Output>
    implements UseCase<Input, Output> {
  final UseCase<Input, Output> _inner;
  final ISessionProvider _sessions;

  AuthorizedUseCaseDecorator(this._inner, this._sessions);

  @override
  Future<Output> execute(Input input) async {
    if (!await _sessions.isAuthenticated()) {
      throw const UnauthorizedException();
    }
    return _inner.execute(input);
  }
}
