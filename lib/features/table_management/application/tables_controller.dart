import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taqueria_vargas/core/services/http_client/http_client_provider.dart';
import '../data/data_sources/tables_remote_data_source.dart';
import '../data/repositories/tables_repository.dart';
import '../domain/entities/table_entity.dart';

final tablesRepositoryProvider = Provider<TablesRepository>((ref) {
  return TablesRepository(
      TablesRemoteDataSource(ref.read(httpClientServiceProvider)));
});

final tablesControllerProvider =
    NotifierProvider<TablesController, TablesState>(TablesController.new);

class TablesState {
  final bool loading;
  final String? error;
  final List<TableEntity> tables;

  const TablesState({this.loading = false, this.error, this.tables = const []});

  TablesState copyWith(
          {bool? loading,
          String? error,
          List<TableEntity>? tables,
          bool clearError = false}) =>
      TablesState(
        loading: loading ?? this.loading,
        error: clearError ? null : error ?? this.error,
        tables: tables ?? this.tables,
      );
}

class TablesController extends Notifier<TablesState> {
  TablesRepository get _repository => ref.read(tablesRepositoryProvider);

  @override
  TablesState build() => const TablesState();

  Future<void> load() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      state = state.copyWith(
          loading: false, tables: await _repository.fetchTables());
    } catch (error) {
      state = state.copyWith(loading: false, error: _message(error));
    }
  }

  Future<bool> add({required String name, required int capacity}) async {
    try {
      final table =
          await _repository.createTable(name: name, capacity: capacity);
      state =
          state.copyWith(tables: [...state.tables, table], clearError: true);
      return true;
    } catch (error) {
      state = state.copyWith(error: _message(error));
      return false;
    }
  }

  Future<void> move(TableEntity table, double x, double y) async {
    final updated = table.copyWith(x: x, y: y);
    state = state.copyWith(
      tables: state.tables
          .map((item) => item.id == table.id ? updated : item)
          .toList(),
    );
    try {
      await _repository.updatePosition(id: table.id, x: x, y: y);
    } catch (error) {
      state = state.copyWith(
          error: 'No se pudo guardar la posición: ${_message(error)}');
    }
  }

  Future<bool> updateShape(TableEntity table, String shape) async {
    final updated = table.copyWith(shape: shape);
    state = state.copyWith(
      tables: state.tables
          .map((item) => item.id == table.id ? updated : item)
          .toList(),
    );
    try {
      await _repository.updateShape(id: table.id, shape: shape);
      return true;
    } catch (error) {
      state = state.copyWith(
        error: 'No se pudo cambiar la forma: ${_message(error)}',
      );
      return false;
    }
  }

  String _message(Object error) =>
      error.toString().replaceFirst('NetworkException: ', '');
}
