import '../../adapters/models/level_data.dart';
import '../../adapters/repositories/data_sources.dart';
import 'api_client.dart';

/// Gateway Dio del catálogo de niveles (GET /levels del backend).
class LevelRemoteGateway implements ILevelRemoteDataSource {
  final ApiClient _api;

  LevelRemoteGateway(this._api);

  @override
  Future<List<LevelData>> fetchLevels() async {
    final data = await _api.get('/levels') as List;
    return data
        .map((e) => LevelData.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
