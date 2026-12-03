import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taqueria_vargas/features/shared/presentation/providers/cool_data_table.dart/cool_data_table_provider.dart';
import 'package:taqueria_vargas/features/shared/presentation/widgets/data_table/paginator/paginator.dart';

class PaginatorDataTable<T> extends ConsumerWidget {
  final List<T> data;
  final List<int> cellsPerPage;
  final int totalDocuments;

  const PaginatorDataTable({
    super.key,
    required this.totalDocuments,
    required this.data,
    required this.cellsPerPage,
  });

  @override
  Widget build(BuildContext context, ref) {
    final coolDataTable = ref.watch(coolDataTableProvider);

    final fallbackQuantity = cellsPerPage.where((quantity) => quantity > 0);
    final validQuantity = coolDataTable.showQuantity > 0
        ? coolDataTable.showQuantity
        : (fallbackQuantity.isNotEmpty ? fallbackQuantity.first : 1);
    final totalPages =
        totalDocuments == 0 ? 1 : (totalDocuments / validQuantity).ceil();

    return Container(
      decoration: BoxDecoration(
          border: Border(
              top: BorderSide(
                  color: Colors.grey.withValues(alpha: .1), width: 1))),
      padding: EdgeInsets.symmetric(vertical: 6, horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ShowingEntries(dataLenght: data.length, cellsPerPage: cellsPerPage),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CurerrentDataLabel(
                dataLenght: data.length,
                totalDocuments: totalDocuments,
                totalPages: totalPages,
              ),
              PreviousButton(
                active: coolDataTable.currentPage != 1,
              ),
              ...List.generate(totalPages.clamp(1, 3), (index) {
                final page = index + 1;
                return ButtonPaginator(
                  active: coolDataTable.currentPage == page,
                  index: page,
                  limit: false,
                );
              }),
              NextButton(
                active: coolDataTable.currentPage != totalPages,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
