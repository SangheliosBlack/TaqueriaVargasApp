import 'package:dio/dio.dart';
import 'package:taqueria_vargas/core/constants/constants.dart';
import 'package:taqueria_vargas/core/services/local_storage/local_storage_service.dart';

class HttpClientInterceptor extends Interceptor {
  final LocalStorageService localStorageService;

  HttpClientInterceptor({required this.localStorageService});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicEndpoint(options.path)) {
      final accessToken = await localStorageService.getValue(
        key: LocalStorageKeys.ACCESS_TOKEN,
      );

      if (accessToken != null && accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
    }

    options.headers.putIfAbsent(
      'Content-Type',
      () => 'application/json; charset=utf-8',
    );

    handler.next(options);
  }

  bool _isPublicEndpoint(String path) {
    const publicEndpoints = [
      '/auth/login',
      '/auth/register',
      '/auth/refresh',
    ];

    return publicEndpoints.any(path.contains);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.type == DioExceptionType.connectionTimeout) {
      handler.next(_withMessage(
        err,
        'La conexión tardó demasiado. Por favor, verifica tu internet.',
      ));
      return;
    }

    if (err.type == DioExceptionType.receiveTimeout) {
      handler.next(_withMessage(
        err,
        'El servidor tardó demasiado en responder.',
      ));
      return;
    }

    if (err.type == DioExceptionType.sendTimeout) {
      handler.next(_withMessage(
        err,
        'El envío de datos tardó demasiado.',
      ));
      return;
    }

    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    final requestPath = err.requestOptions.path;
    if (requestPath.contains('/auth/login') ||
        requestPath.contains('/auth/refresh') ||
        requestPath.contains('/register')) {
      final responseData = err.response?.data;
      final message = responseData is Map
          ? responseData['message']?.toString() ?? 'Unauthorized'
          : 'Unauthorized';

      handler.next(_withMessage(err, message));
      return;
    }

    try {
      await refreshToken();
      handler.resolve(await _retry(err.requestOptions));
    } catch (error) {
      handler.next(
        _withMessage(err, 'Token refresh failed: $error'),
      );
    }
  }

  Future<void> refreshToken() async {
    final refreshToken = await localStorageService.getValue(
      key: LocalStorageKeys.REFRESH_TOKEN,
    );

    if (refreshToken == null || refreshToken.isEmpty) {
      throw Exception('Refresh token not found');
    }

    final dio = Dio(
      BaseOptions(
        baseUrl:
            '${Environments.PATH_URL}/api',
      ),
    );

    try {
      final response = await dio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data['data'];
      if (data is! Map) {
        throw Exception('Invalid refresh response');
      }

      final responseData = Map<String, dynamic>.from(data);
      final accessToken = responseData['accessToken']?.toString();
      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Access token was not returned');
      }

      await localStorageService.setValue(
        key: LocalStorageKeys.ACCESS_TOKEN,
        value: accessToken,
      );

      final newRefreshToken = responseData['refreshToken']?.toString();
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        await localStorageService.setValue(
          key: LocalStorageKeys.REFRESH_TOKEN,
          value: newRefreshToken,
        );
      }
    } finally {
      dio.close(force: true);
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final accessToken = await localStorageService.getValue(
      key: LocalStorageKeys.ACCESS_TOKEN,
    );

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Access token not found');
    }

    return Dio(
      BaseOptions(
        baseUrl: '${Environments.PATH_URL}/api',
      ),
    ).request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: Options(
        method: requestOptions.method,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json; charset=utf-8',
        },
      ),
    );
  }

  DioException _withMessage(DioException error, String message) {
    return DioException(
      requestOptions: error.requestOptions,
      error: message,
      response: error.response,
      message: message,
      type: error.type,
    );
  }
}
