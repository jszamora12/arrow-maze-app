import 'package:flutter/foundation.dart';
import 'api_client.dart';

/// Gateway para el progreso del jugador en el backend remoto.
class PlayerRemoteGateway {
  final ApiClient _api;

  PlayerRemoteGateway(this._api);

  /// Sincroniza el progreso local con el backend y devuelve el progreso
  /// fusionado resultante.
  Future<List<Map<String, dynamic>>> syncProgress(
      List<Map<String, dynamic>> completions) async {
    try {
      final response = await _api.post(
        '/players/sync',
        body: {'completions': completions},
      ) as Map<String, dynamic>;
      
      return List<Map<String, dynamic>>.from(response['merged'] ?? []);
    } catch (e) {
      debugPrint('Error syncing progress: $e');
      rethrow;
    }
  }
}
