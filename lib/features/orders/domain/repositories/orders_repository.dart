import 'package:taqueria_vargas/core/core.dart';
import 'package:taqueria_vargas/features/orders/data/data.dart';
import 'package:taqueria_vargas/features/orders/domain/entities/entities.dart';

abstract interface class OrdersRepository {
  Future<DataState<String>> createOrder(
      {required CreateOrderRequestEntity request});
  Future<DataState<PointPaymentStatus>> startPointPayment(
      {required String orderId});
  Future<DataState<PointPaymentStatus>> getPointPaymentStatus(
      {required String orderId});
  Future<DataState<PointPaymentStatus>> cancelPointPayment(
      {required String orderId});
  Future<DataState<Map<int, OrderEntity>>> fetchAllOrders();
  Future<DataState<(List<OrderSummaryEntity>, int)>> fetchOrderSummaries({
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
