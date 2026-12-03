import 'package:taqueria_vargas/core/resources/data_state.dart';
import 'package:taqueria_vargas/features/customers/data/data_sources/remote/interface/interface.dart';
import 'package:taqueria_vargas/features/customers/data/mappers/customers_entity.dart';
import 'package:taqueria_vargas/features/customers/domain/domain.dart';

class CustomersRepositoryImpl implements CustomersRepository {
  final CustomersRemoteDataSource remoteDataSource;

  CustomersRepositoryImpl({required this.remoteDataSource});

  @override
  Future<DataState<Map<String, CustomerEntity>>> fetchAllCustomers() async {
    final response = await remoteDataSource.fetchAllCustomers();
    if (response is DataSuccess) {
      return DataSuccess(
        CustomerMapper.fromDtoList(dtoList: response.data!.products),
      );
    }
    return DataFailed(response.error!);
  }

  @override
  Future<DataState<CustomerEntity>> createCustomer({
    required CreateCustomerRequestDto request,
  }) async {
    final response = await remoteDataSource.createCustomer(request: request);
    if (response is DataSuccess) {
      return DataSuccess(CustomerMapper.fromDto(dto: response.data!));
    }
    return DataFailed(response.error!);
  }

  @override
  Future<DataState<CustomerEntity>> updateCustomer({
    required String id,
    required CreateCustomerRequestDto request,
  }) async {
    final response =
        await remoteDataSource.updateCustomer(id: id, request: request);
    if (response is DataSuccess) {
      return DataSuccess(CustomerMapper.fromDto(dto: response.data!));
    }
    return DataFailed(response.error!);
  }

  @override
  Future<DataState<bool>> deactivateCustomer({required String id}) {
    return remoteDataSource.deactivateCustomer(id: id);
  }

  @override
  Future<DataState<CustomerOrdersResult>> fetchCustomerOrders({
    required String id,
  }) {
    return remoteDataSource.fetchCustomerOrders(id: id);
  }
}
