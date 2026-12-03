import 'package:dio/dio.dart';

import 'package:taqueria_vargas/core/core.dart';
import 'package:taqueria_vargas/features/orders/data/data_sources/remote/interface/interface.dart';
import 'package:taqueria_vargas/features/orders/data/dtos/dtos.dart';
import 'package:taqueria_vargas/features/orders/domain/entities/entities.dart';

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  final HttpClientService httpClientService;

  OrdersRemoteDataSourceImpl({required this.httpClientService});

  @override
  Future<DataState<FetchAllOrdersResponseDto>> fetchAllOrders() async {
    try {
      final response = await httpClientService.get(path: '/orders');

      if (response.statusCode == 200) {
        final apiResponse = ApiResponse<List<dynamic>>.fromJson(response.data);

        final productsResponseDTO = FetchAllOrdersResponseDto.fromJson(
            data: apiResponse.data!, meta: apiResponse.meta!);

        return DataSuccess(productsResponseDTO);
      } else {
        return DataFailed(DioException(
          message:
              "The server returned an error: ${response.statusMessage ?? 'Unknown error'}",
          requestOptions: RequestOptions(
            path: '/customers',
          ),
        ));
      }
    } on DioException catch (e) {
      return DataFailed(DioException(
        message: e.message,
        requestOptions: e.requestOptions,
      ));
    } catch (e) {
      return DataFailed(DioException(
        message: "An unexpected error occurred: ${e.toString()}",
        requestOptions: RequestOptions(
          path: '/customers',
        ),
      ));
    }
  }

  PointPaymentStatus _pointPaymentStatus(Map<String, dynamic> data) {
    return PointPaymentStatus(
      orderId: data['orderId']?.toString() ?? '',
      pointOrderId: data['pointOrderId']?.toString() ?? '',
      pointStatus: data['pointStatus']?.toString() ?? 'created',
      pointStatusDetail: data['pointStatusDetail']?.toString(),
      paymentStatus: data['paymentStatus']?.toString() ?? 'PENDING',
    );
  }

  Future<DataState<PointPaymentStatus>> _pointRequest({
    required String orderId,
    required String method,
  }) async {
    try {
      final response = method == 'start'
          ? await httpClientService.post(path: '/orders/$orderId/point-payment')
          : method == 'cancel'
              ? await httpClientService.delete(
                  path: '/orders/$orderId/point-payment')
              : await httpClientService.get(
                  path: '/orders/$orderId/point-payment');

      if (response.statusCode != 200 && response.statusCode != 201) {
        return DataFailed(DioException(
          message: response.data['message']?.toString() ??
              'No fue posible consultar el pago de Point.',
          requestOptions: response.requestOptions,
        ));
      }

      final apiResponse =
          ApiResponse<Map<String, dynamic>>.fromJson(response.data);
      if (apiResponse.data == null) {
        return DataFailed(DioException(
          message: 'La respuesta de Point no contiene información del pago.',
          requestOptions: response.requestOptions,
        ));
      }

      return DataSuccess(_pointPaymentStatus(apiResponse.data!));
    } on DioException catch (error) {
      return DataFailed(error);
    } catch (error) {
      return DataFailed(DioException(
        message: 'No fue posible interpretar el pago de Point: $error',
        requestOptions: RequestOptions(path: '/orders/$orderId/point-payment'),
      ));
    }
  }

  @override
  Future<DataState<PointPaymentStatus>> startPointPayment(
      {required String orderId}) {
    return _pointRequest(orderId: orderId, method: 'start');
  }

  @override
  Future<DataState<PointPaymentStatus>> getPointPaymentStatus(
      {required String orderId}) {
    return _pointRequest(orderId: orderId, method: 'status');
  }

  @override
  Future<DataState<PointPaymentStatus>> cancelPointPayment(
      {required String orderId}) {
    return _pointRequest(orderId: orderId, method: 'cancel');
  }

  @override
  Future<DataState<(List<OrderSummaryDto>, int)>> fetchOrderSummaries({
    required int page,
    required int limit,
    String? search,
    String? sortBy,
    bool sortAscending = false,
    String? status,
  }) async {
    try {
      final response = await httpClientService.get(
        path: '/orders',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (search != null && search.trim().isNotEmpty) 'search': search,
          if (sortBy != null) 'sortBy': sortBy,
          if (sortBy != null) 'sortOrder': sortAscending ? 'asc' : 'desc',
          if (status != null) 'status': status,
        },
      );

      if (response.statusCode != 200) {
        return DataFailed(DioException(
          message:
              response.statusMessage ?? 'No fue posible consultar las órdenes.',
          requestOptions: response.requestOptions,
        ));
      }

      final apiResponse =
          ApiResponse<Map<String, dynamic>>.fromJson(response.data);
      final rows = apiResponse.data?['rows'] as List<dynamic>? ?? const [];
      final totalDocuments =
          response.data['pagination']?['totalDocuments'] as int? ?? rows.length;
      final orders = rows
          .whereType<Map<String, dynamic>>()
          .map(OrderSummaryDto.fromJson)
          .toList();

      return DataSuccess((orders, totalDocuments));
    } on DioException catch (error) {
      return DataFailed(error);
    } catch (error) {
      return DataFailed(DioException(
        message: 'No fue posible interpretar las órdenes: $error',
        requestOptions: RequestOptions(path: '/orders'),
      ));
    }
  }

  @override
  Future<DataState<String>> createOrder(
      {required CreateOrderRequestEntity request}) async {
    try {
      final response = await httpClientService.post(
        path: '/orders',
        data: request.toJson(),
      );

      if (response.statusCode == 201) {
        final apiResponse =
            ApiResponse<Map<String, dynamic>>.fromJson(response.data);

        final orderId = apiResponse.data!['id']?.toString();
        if (orderId == null || orderId.isEmpty) {
          return DataFailed(DioException(
            message: 'La respuesta no contiene el identificador de la orden.',
            requestOptions: response.requestOptions,
          ));
        }

        return DataSuccess(orderId);
      } else if (response.statusCode == 404) {
        return DataFailed(DioException(
            message: response.data['message'] ?? 'Not Found',
            requestOptions: RequestOptions()));
      } else {
        return DataFailed(DioException(
          message:
              "The server returned an error: ${response.statusMessage ?? 'Unknown error'}",
          requestOptions: RequestOptions(
            path: '/customers/create',
          ),
        ));
      }
    } catch (e) {
      return DataFailed(DioException(
        message: e.toString(),
        requestOptions: RequestOptions(
          path: '/customers/create',
        ),
      ));
    }
  }

  @override
  Future<DataState<ProductDetailOrderDto>> getDetailOrder(
      {required int orderId}) async {
    try {
      final response = await httpClientService
          .post(path: '/customers/create', data: {"orderId": orderId});

      if (response.statusCode == 201) {
        final apiResponse =
            ApiResponse<Map<String, dynamic>>.fromJson(response.data);

        final productsResponseDTO =
            ProductDetailOrderDto.fromJson(apiResponse.data!);

        return DataSuccess(productsResponseDTO);
      } else {
        return DataFailed(DioException(
          message:
              "The server returned an error: ${response.statusMessage ?? 'Unknown error'}",
          requestOptions: RequestOptions(
            path: '/customers/create',
          ),
        ));
      }
    } on DioException catch (e) {
      return DataFailed(DioException(
        message: e.message,
        requestOptions: e.requestOptions,
      ));
    } catch (e) {
      return DataFailed(DioException(
        message: "An unexpected error occurred: ${e.toString()}",
        requestOptions: RequestOptions(
          path: '/customers/create',
        ),
      ));
    }
  }
}
