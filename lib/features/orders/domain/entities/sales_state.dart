import 'package:taqueria_vargas/features/orders/domain/entities/order/order_entity.dart';
import 'package:taqueria_vargas/features/orders/domain/entities/order_summary_entity.dart';

class OrdersState {
  final Map<int, OrderEntity> orderList;
  final List<OrderSummaryEntity> orderSummaries;
  final bool isLoading;
  final String errorMessage;
  final int totalDocuments;

  OrdersState({
    this.orderList = const {},
    this.orderSummaries = const [],
    this.isLoading = false,
    this.errorMessage = 'JaMON',
    this.totalDocuments = 0,
  });

  OrdersState copyWith(
      {Map<int, OrderEntity>? orderList,
      List<OrderSummaryEntity>? orderSummaries,
      bool? isLoading,
      String? errorMessage,
      int? totalDocuments}) {
    return OrdersState(
        orderList: orderList ?? this.orderList,
        orderSummaries: orderSummaries ?? this.orderSummaries,
        isLoading: isLoading ?? this.isLoading,
        errorMessage: errorMessage ?? this.errorMessage,
        totalDocuments: totalDocuments ?? this.totalDocuments);
  }
}
