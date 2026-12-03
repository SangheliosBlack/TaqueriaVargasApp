import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taqueria_vargas/core/utils/errors/datasource_exception.dart';
import 'package:taqueria_vargas/core/constants/environments.dart';
import 'package:taqueria_vargas/core/resources/handle_api_request.dart';

import '../local_storage/local_storage_service.dart';
import 'http_client.dart';

class HttpClientServiceImpl extends HttpClientService {
  late final Dio _dio;

  final Ref<HttpClientService> ref;

  final LocalStorageService localStorageService;

  HttpClientServiceImpl(
      {required this.localStorageService, required this.ref}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: '${Environments.PATH_URL}/api',
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
        sendTimeout: const Duration(seconds: 5),
      ),
    );

    _dio.interceptors.clear();
    _dio.interceptors
        .add(HttpClientInterceptor(localStorageService: localStorageService));

    /*
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
    */
  }

  @override
  Future post({required String path, Map<String, dynamic>? data}) async {
    return handleApiRequest(() async {
      return await _dio.post(path, data: data);
    });
  }

  @override
  Future get({
    required String path,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final Response<dynamic> response =
          await _dio.get(path, queryParameters: queryParameters);

      return response;
    } on DioException catch (e) {
      throw NetworkException(
          message: e.response?.statusMessage ?? "",
          statusCode: e.response!.statusCode ?? 0);
    }
  }

  @override
  Future delete({required String path}) async {
    try {
      final Response<dynamic> response = await _dio.delete(path);

      return response;
    } on DioException catch (e) {
      throw NetworkException(
          message: e.response?.statusMessage ?? "",
          statusCode: e.response!.statusCode ?? 0);
    }
  }

  @override
  Future put({required String path, required Map<String, dynamic> data}) async {
    try {
      final Response<dynamic> response = await _dio.put(path, data: data);

      return response;
    } on DioException catch (e) {
      throw NetworkException(
          message: e.response?.statusMessage ?? "",
          statusCode: e.response!.statusCode ?? 0);
    }
  }

  @override
  Future patch(
      {required String path, required Map<String, dynamic> data}) async {
    try {
      final Response<dynamic> response = await _dio.patch(path, data: data);

      return response;
    } on DioException catch (e) {
      throw NetworkException(
          message: e.response?.statusMessage ?? "",
          statusCode: e.response!.statusCode ?? 0);
    }
  }
}
