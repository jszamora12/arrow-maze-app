import 'package:dio/dio.dart';

/// **Adapter** sobre Dio: expone la mínima interfaz HTTP que los gateways
/// necesitan (get/post con JSON) y esconde la API completa de la librería.
/// Cambiar de cliente HTTP mañana significa tocar solo este archivo.
///
/// Si se inyecta [tokenProvider], cada petición sale con el header
/// `Authorization: Bearer <token>` cuando hay sesión activa.
class ApiClient {
  final Dio _dio;
  final Future<String?> Function()? _tokenProvider;

  ApiClient(this._dio, {Future<String?> Function()? tokenProvider})
      : _tokenProvider = tokenProvider; // ignore: prefer_initializing_formals

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final response = await _dio.get<dynamic>(
      path,
      queryParameters: query,
      options: await _authOptions(),
    );
    return response.data;
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final response = await _dio.post<dynamic>(
      path,
      data: body,
      options: await _authOptions(),
    );
    return response.data;
  }

  Future<Options?> _authOptions() async {
    final token = await _tokenProvider?.call();
    if (token == null) return null;
    return Options(headers: {'Authorization': 'Bearer $token'});
  }
}
