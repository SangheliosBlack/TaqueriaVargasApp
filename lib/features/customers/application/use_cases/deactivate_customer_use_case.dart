import 'package:taqueria_vargas/core/resources/data_state.dart';
import 'package:taqueria_vargas/features/customers/domain/domain.dart';

class DeactivateCustomerUseCase {
  final CustomersRepository repository;

  const DeactivateCustomerUseCase(this.repository);

  Future<DataState<bool>> execute({required String id}) {
    return repository.deactivateCustomer(id: id);
  }
}
