import 'api_client.dart';

/// Gateway de autenticación contra el backend: registra o loguea y devuelve
/// el token JWT que la capa de datos guarda en la sesión local.
class AuthRemoteGateway {
  final ApiClient _api;

  AuthRemoteGateway(this._api);

  Future<String> register({
    required String userId,
    required String email,
    required String username,
    required String password,
  }) async {
    final data = await _api.post('/auth/register', body: {
      'userId': userId,
      'email': email,
      'username': username,
      'password': password,
    }) as Map<String, dynamic>;
    return data['token'] as String;
  }

  Future<String> login({required String email, required String password}) async {
    final data = await _api.post('/auth/login', body: {
      'email': email,
      'password': password,
    }) as Map<String, dynamic>;
    return data['token'] as String;
  }
}
