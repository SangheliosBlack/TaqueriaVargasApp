import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taqueria_vargas/features/orders/application/use_cases/use_cases.dart';
import 'package:taqueria_vargas/features/orders/domain/repositories/orders_repository.dart';
import 'package:taqueria_vargas/features/orders/domain/repositories/orders_repository_di.dart';

class OrdersUseCases {
  final Ref ref;

  OrdersUseCases({required this.ref});

  FetchAllOrdersUseCase get fetchAllOrders => ref.read(fetchAllUseCaseOrdersDi);

  CreaseOrderUseCase get createOrder => ref.read(createOrderUseCaseDi);

  OrdersRepository get repository => ref.read(ordersRepositoryDi);
}

final useCasesOrders = Provider((ref) => OrdersUseCases(ref: ref));
