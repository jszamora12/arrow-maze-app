import '../../domain/builders/board_from_json_director.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/ports/i_level_repository.dart';
import '../../domain/value_objects/level_id.dart';
import 'base_use_case.dart';

/// Caso de uso: carga un nivel y lo deja listo para jugar como [GameSession].
///
/// Orquesta dos pasos: obtiene la definición del nivel desde [ILevelRepository] y
/// construye su tablero a partir del JSON de layout usando el **Builder/Director**
/// del dominio ([BoardFromJsonDirector]). Devuelve la sesión en su estado inicial
/// (Menú); iniciar la partida es decisión del ViewModel.
class LoadLevelUseCase extends BaseUseCase<LevelId, GameSession> {
  final ILevelRepository _levels;
  final BoardFromJsonDirector _director;

  LoadLevelUseCase(this._levels, this._director);

  @override
  Future<GameSession> run(LevelId input) async {
    final level = await _levels.getById(input);
    if (level == null) {
      throw StateError('No existe el nivel $input');
    }
    final layoutJson = await _levels.getLayoutJson(input);
    final board = _director.construct(layoutJson);
    return GameSession(level: level, board: board);
  }
}
