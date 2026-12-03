import 'package:dio/dio.dart';
import 'package:taqueria_vargas/features/customers/data/data_sources/remote/interface/customers_remote_data_source.dart';
import 'package:taqueria_vargas/features/customers/data/dtos/dtos.dart';
import 'package:taqueria_vargas/features/customers/domain/entities/create_customer_request_dto.dart';
import 'package:taqueria_vargas/features/customers/domain/entities/customer_order_entity.dart';

import 'package:taqueria_vargas/core/core.dart';

class CustomersRemoteDataSourceImpl implements CustomersRemoteDataSource {
  final HttpClientServiceImpl httpClientService;

  CustomersRemoteDataSourceImpl({required this.httpClientService});

  @override
  Future<DataState<FetchAllCustomersResponseDto>> fetchAllCustomers() async {
    try {
      final response = await httpClientService.get(
        path: '/clients',
        queryParameters: {'page': 1, 'limit': 100},
      );
      if (response.statusCode == 200) {
        final apiResponse = ApiResponse<dynamic>.fromJson(response.data);
        final rawData = apiResponse.data;
        final rows = rawData is Map<String, dynamic>
            ? rawData['rows'] as List<dynamic>? ?? const []
            : rawData as List<dynamic>? ?? const [];
        return DataSuccess(FetchAllCustomersResponseDto.fromJson(rows));
      }
      return DataFailed(_error(response, '/clients'));
    } on DioException catch (e) {
      return DataFailed(e);
    } catch (e) {
      return DataFailed(_unexpectedError(e, '/clients'));
    }
  }

  @override
  Future<DataState<CustomerDto>> createCustomer({
    required CreateCustomerRequestDto request,
  }) async {
    try {
      final response = await httpClientService.post(
        path: '/clients',
        data: request.toJson(),
      );
      if (response.statusCode == 201) {
        final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
          response.data,
        );
        final data = apiResponse.data?['client'] as Map<String, dynamic>? ??
            apiResponse.data!;
        return DataSuccess(CustomerDto.fromJson(data));
      }
      return DataFailed(_error(response, '/clients'));
    } on DioException catch (e) {
      return DataFailed(e);
    } catch (e) {
      return DataFailed(_unexpectedError(e, '/clients'));
    }
  }

  @override
  Future<DataState<CustomerDto>> updateCustomer({
    required String id,
    required CreateCustomerRequestDto request,
  }) async {
    try {
      final response = await httpClientService.patch(
        path: '/clients/$id',
        data: request.toJson(),
      );
      if (response.statusCode == 200) {
        final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
          response.data,
        );
        return DataSuccess(CustomerDto.fromJson(apiResponse.data!));
      }
      return DataFailed(_error(response, '/clients/$id'));
    } on DioException catch (e) {
      return DataFailed(e);
    } catch (e) {
      return DataFailed(_unexpectedError(e, '/clients/$id'));
    }
  }

  @override
  Future<DataState<bool>> deactivateCustomer({required String id}) async {
    try {
      final response = await httpClientService.delete(path: '/clients/$id');
      if (response.statusCode == 200) return const DataSuccess(true);
      return DataFailed(_error(response, '/clients/$id'));
    } on DioException catch (e) {
      return DataFailed(e);
    } catch (e) {
      return DataFailed(_unexpectedError(e, '/clients/$id'));
    }
  }

  @override
  Future<DataState<CustomerOrdersResult>> fetchCustomerOrders({
    required String id,
  }) async {
    try {
      final response = await httpClientService.get(
        path: '/clients/$id/orders',
      );
      if (response.statusCode != 200) {
        return DataFailed(_error(response, '/clients/$id/orders'));
      }

      final apiResponse = ApiResponse<dynamic>.fromJson(response.data);
      final rawData = apiResponse.data;
      final rows = rawData is Map<String, dynamic>
          ? rawData['rows'] as List<dynamic>? ?? const []
          : const <dynamic>[];
      final pagination = response.data['pagination'] as Map<String, dynamic>?;

      return DataSuccess(
        CustomerOrdersResult(
          orders: rows
              .whereType<Map<String, dynamic>>()
              .map(_orderFromJson)
              .toList(),
          totalOrders: (pagination?['totalOrders'] as num?)?.toInt() ?? 0,
          totalSpent: (pagination?['totalSpent'] as num?)?.toDouble() ?? 0,
        ),
      );
    } on DioException catch (e) {
      return DataFailed(e);
    } catch (e) {
      return DataFailed(_unexpectedError(e, '/clients/$id/orders'));
    }
  }

  static CustomerOrderEntity _orderFromJson(Map<String, dynamic> json) {
    return CustomerOrderEntity(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      folio: json['folio']?.toString() ?? '',
      total: (json['total'] as num?)?.toDouble() ?? 0,
      status: json['status']?.toString() ?? '',
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }

  static DioException _error(Response<dynamic> response, String path) {
    return DioException(
      message: response.statusMessage ?? 'The server returned an error',
      requestOptions: RequestOptions(path: path),
    );
  }

  static DioException _unexpectedError(Object error, String path) {
    return DioException(
      message: 'An unexpected error occurred: $error',
      requestOptions: RequestOptions(path: path),
    );
  }
}
