import 'package:taqueria_vargas/core/resources/data_state.dart';
import 'package:taqueria_vargas/features/customers/domain/domain.dart';

class UpdateCustomerUseCase {
  final CustomersRepository repository;

  const UpdateCustomerUseCase(this.repository);

  Future<DataState<CustomerEntity>> execute({
    required String id,
    required CreateCustomerRequestDto request,
  }) {
    return repository.updateCustomer(id: id, request: request);
  }
}
