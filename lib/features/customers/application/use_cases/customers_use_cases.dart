import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:taqueria_vargas/features/customers/application/use_cases/use_cases.dart';
import 'package:taqueria_vargas/features/customers/domain/domain.dart';

class CustomersUseCases {
  final Ref ref;

  CustomersUseCases({required this.ref});

  FetchAllCustomersUseCase get fetchAllCustomers =>
      ref.read(fetchAllCustomersUseCaseDi);
  CreateCustomerUseCase get createCustomer => ref.read(createCustomerUseCaseDi);
  CustomersRepository get repository => ref.read(customersRespositoryDi);
  UpdateCustomerUseCase get updateCustomer => UpdateCustomerUseCase(repository);
  DeactivateCustomerUseCase get deactivateCustomer =>
      DeactivateCustomerUseCase(repository);
  FetchCustomerOrdersUseCase get fetchCustomerOrders =>
      FetchCustomerOrdersUseCase(repository);
}

final useCasesCustomers = Provider((ref) => CustomersUseCases(ref: ref));
