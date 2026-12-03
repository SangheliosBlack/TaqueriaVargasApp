import 'package:taqueria_vargas/core/core.dart';
import 'package:taqueria_vargas/features/orders/data/data.dart';
import 'package:taqueria_vargas/features/orders/data/mappers/order_mapper.dart';
import 'package:taqueria_vargas/features/orders/domain/domain.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersRemoteDataSource remoteDataSource;

  OrdersRepositoryImpl({required this.remoteDataSource});

  @override
  Future<DataState<String>> createOrder(
      {required CreateOrderRequestEntity request}) async {
    final remoteResponse = await remoteDataSource.createOrder(request: request);

    if (remoteResponse is DataSuccess) {
      return DataSuccess(remoteResponse.data!);
    } else {
      return DataFailed(remoteResponse.error!);
    }
  }

  @override
  Future<DataState<PointPaymentStatus>> startPointPayment(
      {required String orderId}) {
    return remoteDataSource.startPointPayment(orderId: orderId);
  }

  @override
  Future<DataState<PointPaymentStatus>> getPointPaymentStatus(
      {required String orderId}) {
    return remoteDataSource.getPointPaymentStatus(orderId: orderId);
  }

  @override
  Future<DataState<PointPaymentStatus>> cancelPointPayment(
      {required String orderId}) {
    return remoteDataSource.cancelPointPayment(orderId: orderId);
  }

  @override
  Future<DataState<Map<int, OrderEntity>>> fetchAllOrders() async {
    final remoteResponse = await remoteDataSource.fetchAllOrders();

    if (remoteResponse is DataSuccess) {
      final responseToEntity =
          OrderMapper.toSaleEntityMap(dtoList: remoteResponse.data!.orders);

      return DataSuccess(responseToEntity);
    } else {
      return DataFailed(remoteResponse.error!);
    }
  }

  @override
  Future<DataState<(List<OrderSummaryEntity>, int)>> fetchOrderSummaries({
    required int page,
    required int limit,
    String? search,
    String? sortBy,
    bool sortAscending = false,
    String? status,
  }) async {
    final remoteResponse = await remoteDataSource.fetchOrderSummaries(
      page: page,
      limit: limit,
      search: search,
      sortBy: sortBy,
      sortAscending: sortAscending,
      status: status,
    );

    if (remoteResponse is DataSuccess) {
      return DataSuccess((
        remoteResponse.data!.$1.map((dto) => dto.toEntity()).toList(),
        remoteResponse.data!.$2,
      ));
    }

    return DataFailed(remoteResponse.error!);
  }

  @override
  Future<DataState<ProductDetailOrderDto>> getDetailOrder(
      {required int orderId}) {
    throw UnimplementedError();
  }
}
