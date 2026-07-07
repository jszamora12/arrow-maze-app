import 'package:hive/hive.dart';

import '../../adapters/repositories/data_sources.dart';
import '../../application/ports/i_session_provider.dart';

/// DAO Hive de la sesión de usuario. Implementa dos contratos:
/// [ISessionProvider] (lectura, lo consume el AuthorizedUseCaseDecorator y el
/// ApiClient para el header Bearer) e [ISessionStorage] (escritura tras
/// login/logout).
class SessionDao implements ISessionProvider, ISessionStorage {
  static const boxName = 'session';
  static const _tokenKey = 'token';

  final Box<dynamic> _box;

  SessionDao(this._box);

  @override
  Future<bool> isAuthenticated() async => _box.get(_tokenKey) != null;

  @override
  Future<String?> authToken() async => _box.get(_tokenKey) as String?;

  @override
  Future<void> saveToken(String token) => _box.put(_tokenKey, token);

  @override
  Future<void> clearToken() => _box.delete(_tokenKey);
}
