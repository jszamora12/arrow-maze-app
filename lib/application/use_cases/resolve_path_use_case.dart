import '../../domain/entities/game_session.dart';
import '../../domain/services/path_resolution_service.dart';
import '../../domain/value_objects/traversal.dart';
import 'base_use_case.dart';

/// Caso de uso: resuelve el camino que recorrería el personaje con la
/// configuración actual de flechas (la acción "Go").
///
/// Delega el algoritmo al servicio de dominio [PathResolutionService] y devuelve
/// el [PathResult] (victoria, bloqueado, fuera del tablero o bucle) para que el
/// ViewModel anime el recorrido y decida el siguiente paso.
class ResolvePathUseCase extends BaseUseCase<GameSession, PathResult> {
  final PathResolutionService _resolver;

  ResolvePathUseCase(this._resolver);

  @override
  Future<PathResult> run(GameSession input) async {
    return _resolver.resolve(input.board);
  }
}
