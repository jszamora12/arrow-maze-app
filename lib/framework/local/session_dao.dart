import 'dart:convert';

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
  Future<String?> get currentUsername async {
    final token = await authToken();
    if (token == null) return null;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(decoded) as Map<String, dynamic>;
      return map['username'] as String?;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveToken(String token) => _box.put(_tokenKey, token);

  @override
  Future<void> clearToken() => _box.delete(_tokenKey);
}
