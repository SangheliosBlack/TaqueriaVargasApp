import 'package:dio/dio.dart';
import 'package:taqueria_vargas/core/services/http_client/http_client_service_impl.dart';
import 'package:taqueria_vargas/core/utils/errors/datasource_exception.dart';
import '../dtos/table_dto.dart';

class TablesRemoteDataSource {
  final HttpClientServiceImpl client;
  const TablesRemoteDataSource(this.client);

  Future<List<TableDto>> fetchTables() async {
    try {
      final response = await client.get(path: '/tables');
      _ensureSuccess(response);
      final list = _extractTableList(response.data);
      return list
          .map((item) =>
              TableDto.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } on NetworkException {
      rethrow;
    } on DioException catch (error) {
      throw NetworkException(
          message: error.message ?? 'No fue posible cargar las mesas');
    } catch (error) {
      throw UnknownException(message: error.toString(), originalError: error);
    }
  }

  static List<dynamic> _extractTableList(dynamic payload) {
    dynamic data = payload;
    if (data is Map && data['data'] != null) {
      data = data['data'];
    }

    if (data is List) return data;

    if (data is Map) {
      for (final key in ['tables', 'rows', 'items', 'results']) {
        if (data[key] is List) return data[key] as List<dynamic>;
      }
    }

    throw UnknownException(
      message: 'La respuesta de mesas no contiene una lista válida',
    );
  }

  Future<TableDto> createTable(
      {required String name, required int capacity}) async {
    final response = await client.post(
      path: '/tables',
      data: {
        'name': name,
        'capacity': capacity,
        'position': {
          'x': 0.1,
          'y': 0.1,
          'width': 90,
          'height': 90,
          'rotation': 0,
        },
      },
    );
    _ensureSuccess(response);
    final data = response.data is Map
        ? response.data['data'] ?? response.data
        : response.data;
    return TableDto.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> updatePosition({
    required String id,
    required double x,
    required double y,
  }) async {
    final response = await client.patch(
      path: '/tables/$id',
      data: {
        'position': {
          'x': x,
          'y': y,
          'width': 90,
          'height': 90,
          'rotation': 0,
        },
      },
    );
    _ensureSuccess(response);
  }

  Future<void> updateShape({
    required String id,
    required String shape,
  }) async {
    final response = await client.patch(
      path: '/tables/$id',
      data: {'shape': shape},
    );
    _ensureSuccess(response);
  }

  static void _ensureSuccess(dynamic response) {
    final code = response.statusCode as int?;
    if (code == null || code < 200 || code >= 300) {
      throw ServerException(
        message: response.statusMessage?.toString() ??
            'El servidor devolvió un error',
        statusCode: code ?? 0,
      );
    }
  }
}
