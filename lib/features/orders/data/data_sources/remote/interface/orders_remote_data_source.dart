import 'package:taqueria_vargas/features/orders/data/dtos/dtos.dart';
import 'package:taqueria_vargas/features/orders/domain/domain.dart';
import 'package:taqueria_vargas/core/core.dart';

abstract interface class OrdersRemoteDataSource {
  Future<DataState<String>> createOrder(
      {required CreateOrderRequestEntity request});
  Future<DataState<PointPaymentStatus>> startPointPayment(
      {required String orderId});
  Future<DataState<PointPaymentStatus>> getPointPaymentStatus(
      {required String orderId});
  Future<DataState<PointPaymentStatus>> cancelPointPayment(
      {required String orderId});
  Future<DataState<FetchAllOrdersResponseDto>> fetchAllOrders();
  Future<DataState<(List<OrderSummaryDto>, int)>> fetchOrderSummaries({
    required int page,
    required int limit,
    String? search,
    String? sortBy,
    bool sortAscending = false,
    String? status,
  });
  Future<DataState<ProductDetailOrderDto>> getDetailOrder(
      {required int orderId});
}
