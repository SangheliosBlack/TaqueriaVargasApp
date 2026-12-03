import 'package:taqueria_vargas/core/resources/data_state.dart';
import 'package:taqueria_vargas/features/customers/domain/domain.dart';

class FetchCustomerOrdersUseCase {
  final CustomersRepository repository;

  const FetchCustomerOrdersUseCase(this.repository);

  Future<DataState<CustomerOrdersResult>> execute({required String id}) {
    return repository.fetchCustomerOrders(id: id);
  }
}
