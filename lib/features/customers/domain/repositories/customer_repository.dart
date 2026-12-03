import 'package:taqueria_vargas/core/resources/data_state.dart';
import 'package:taqueria_vargas/features/customers/domain/entities/entities.dart';

abstract interface class CustomersRepository {
  Future<DataState<Map<String, CustomerEntity>>> fetchAllCustomers();
  Future<DataState<CustomerEntity>> createCustomer(
      {required CreateCustomerRequestDto request});
  Future<DataState<CustomerEntity>> updateCustomer(
      {required String id, required CreateCustomerRequestDto request});
  Future<DataState<bool>> deactivateCustomer({required String id});
  Future<DataState<CustomerOrdersResult>> fetchCustomerOrders(
      {required String id});
}
