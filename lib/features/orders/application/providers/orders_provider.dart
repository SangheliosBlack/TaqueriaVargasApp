import 'package:taqueria_vargas/core/resources/data_state.dart';
import 'package:taqueria_vargas/features/auth/presentation/providers/auth_provider.dart';
import 'package:taqueria_vargas/features/auth/presentation/providers/auth_state.dart';
import 'package:taqueria_vargas/features/orders/application/use_cases/orders_use_cases.dart';
import 'package:taqueria_vargas/features/orders/domain/entities/create_order_request_entity.dart';
import 'package:taqueria_vargas/features/orders/domain/entities/order/order_entity.dart';
import 'package:taqueria_vargas/features/orders/domain/entities/sales_state.dart';
import 'package:taqueria_vargas/features/point_of_sale/application/providers/order_cart/order_cart_provider.dart';
import 'package:taqueria_vargas/features/point_of_sale/application/providers/order_cart/order_cart_state.dart';
import 'package:taqueria_vargas/features/shared/presentation/providers/cool_data_table.dart/cool_data_table_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'orders_provider.g.dart';

@Riverpod(keepAlive: true)
class Orders extends _$Orders {
  @override
  OrdersState build() => OrdersState();

  OrdersUseCases get useCases => ref.read(useCasesOrders);
  AuthState get userState => ref.read(authProvider);
  OrderCartState get orderCartState => ref.read(orderCartProvider);

  String? _sortField(int? columnIndex) {
    switch (columnIndex) {
      case 0:
        return 'folio';
      case 4:
        return 'total';
      case 7:
        return 'createdAt';
      default:
        return null;
    }
  }

  Future<void> fetchAllOrders(
      {int page = 1, int limit = 20, String? status}) async {
    state = state.copyWith(isLoading: true);
    final table = ref.read(coolDataTableProvider);
    final response = await useCases.repository.fetchOrderSummaries(
      page: page,
      limit: limit,
      search: table.searchText,
      sortBy: _sortField(table.sortColumnIndex),
      sortAscending: table.sortAscending,
      status: status,
    );

    if (response is DataSuccess) {
      state = state.copyWith(
        orderSummaries: response.data!.$1,
        totalDocuments: response.data!.$2,
      );
    }

    state = state.copyWith(isLoading: false);
  }

  Future<void> refresFetchAllOrders(
      {int page = 1, int limit = 20, String? status}) async {
    state = state.copyWith(isLoading: true);

    final table = ref.read(coolDataTableProvider);
    final response = await useCases.repository.fetchOrderSummaries(
      page: page,
      limit: limit,
      search: table.searchText,
      sortBy: _sortField(table.sortColumnIndex),
      sortAscending: table.sortAscending,
      status: status,
    );

    if (response is DataSuccess) {
      state = state.copyWith(
        orderSummaries: response.data!.$1,
        totalDocuments: response.data!.$2,
      );
    }

    state = state.copyWith(isLoading: false);
  }

  Future<OrderEntity?> fetchOrderById(String id) async {
    final orderId = int.tryParse(id);
    if (orderId == null) return null;

    final cachedOrder = state.orderList[orderId];
    if (cachedOrder != null) return cachedOrder;

    final response = await useCases.repository.fetchAllOrders();
    if (response is! DataSuccess || response.data == null) return null;

    state = state.copyWith(orderList: response.data!);
    return response.data![orderId];
  }

  Future<({OrderEntity? order, String error})> searchOrderById(
      {required String id}) async {
    final parsedId = int.tryParse(id);

    if (parsedId == null) {
      return (
        order: null,
        error: 'El código escaneado no es un número válido.'
      );
    }

    final order = state.orderList[parsedId];

    if (order != null) return (order: order, error: '');

    return (
      order: null,
      error: 'No se encontró ninguna orden registrada con ese código.'
    );
  }

  Future<bool> createOrder() async {
    state = state.copyWith(isLoading: true, errorMessage: '');

    final requestDto = CreateOrderRequestEntity(
        customerId: orderCartState.clientSelected?.id.toString(),
        items: orderCartState.productListToOrder,
        note: orderCartState.note);

    final response = await useCases.createOrder(request: requestDto);

    if (response is DataSuccess) {
      state = state.copyWith(isLoading: false);
      return true;
    } else {
      state = state.copyWith(
          errorMessage: response.error!.message, isLoading: false);

      return false;
    }
  }

  Future<bool> createPointOrder() async {
    state = state.copyWith(isLoading: true, errorMessage: '');

    final request = CreateOrderRequestEntity(
      customerId: orderCartState.clientSelected?.id.toString(),
      items: orderCartState.productListToOrder,
      note: orderCartState.note,
    );
    final orderResponse = await useCases.createOrder(request: request);
    if (orderResponse is! DataSuccess || orderResponse.data == null) {
      state = state.copyWith(
        errorMessage:
            orderResponse.error?.message ?? 'No fue posible crear la orden.',
        isLoading: false,
      );
      return false;
    }

    final startResponse = await useCases.repository.startPointPayment(
      orderId: orderResponse.data!,
    );
    if (startResponse is! DataSuccess || startResponse.data == null) {
      state = state.copyWith(
        errorMessage: startResponse.error?.message ??
            'No fue posible enviar la orden a Point.',
        isLoading: false,
      );
      return false;
    }

    var payment = startResponse.data!;
    for (var attempt = 0; attempt < 30 && !payment.isFinal; attempt++) {
      await Future<void>.delayed(const Duration(seconds: 2));
      final statusResponse = await useCases.repository.getPointPaymentStatus(
        orderId: orderResponse.data!,
      );
      if (statusResponse is! DataSuccess || statusResponse.data == null) {
        state = state.copyWith(
          errorMessage: statusResponse.error?.message ??
              'No fue posible consultar el estado de Point.',
          isLoading: false,
        );
        return false;
      }
      payment = statusResponse.data!;
    }

    if (!payment.isPaid) {
      state = state.copyWith(
        errorMessage: payment.pointStatusDetail ??
            'El pago no fue aprobado por la terminal.',
        isLoading: false,
      );
      return false;
    }

    state = state.copyWith(isLoading: false);
    return true;
  }
}
