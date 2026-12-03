import '../../domain/entities/table_entity.dart';
import '../data_sources/tables_remote_data_source.dart';

class TablesRepository {
  final TablesRemoteDataSource remote;
  const TablesRepository(this.remote);

  Future<List<TableEntity>> fetchTables() async =>
      (await remote.fetchTables()).map((dto) => dto.toEntity()).toList();

  Future<TableEntity> createTable(
          {required String name, required int capacity}) async =>
      (await remote.createTable(name: name, capacity: capacity)).toEntity();

  Future<void> updatePosition(
          {required String id, required double x, required double y}) =>
      remote.updatePosition(id: id, x: x, y: y);

  Future<void> updateShape({required String id, required String shape}) =>
      remote.updateShape(id: id, shape: shape);
}
