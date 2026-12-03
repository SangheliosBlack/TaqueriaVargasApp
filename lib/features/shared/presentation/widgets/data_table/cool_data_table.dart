import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqueria_vargas/core/resources/mappable.dart';
import 'package:taqueria_vargas/core/config/themes/main_theme.dart';
import 'package:taqueria_vargas/features/shared/presentation/providers/cool_data_table.dart/cool_data_table_provider.dart';
import 'package:taqueria_vargas/features/shared/presentation/providers/cool_data_table.dart/cool_data_table_state.dart';
import 'package:taqueria_vargas/features/shared/presentation/widgets/widgets.dart';
import 'package:taqueria_vargas/helpers/extensions.dart';

class CoolDataTable<T extends Mappable> extends ConsumerWidget {
  final List<RowHeader> headers;
  final bool? canEdit;
  final List<T> data;
  final bool isSelectable;
  final String? title;
  final List<Widget> Function(T item) buildRow;
  final List<int>? cellsPerPage;
  final int? totalDocuments;
  final VoidCallback? onRefresh;
  final void Function(T item) onRowTap;
  final bool isLoading;
  final List<Widget>? actionButtons;
  final List<Widget>? filtersButtons;
  final List<Widget>? charts;
  final ValueChanged<String>? onSearch;
  final void Function(int columnIndex, bool ascending)? onSort;
  final ValueChanged<int>? onPageChanged;
  final ValueChanged<int>? onShowQuantityChanged;

  const CoolDataTable(
      {super.key,
      required this.data,
      this.canEdit = false,
      required this.headers,
      required this.buildRow,
      this.isSelectable = false,
      this.title = "",
      this.cellsPerPage,
      this.totalDocuments,
      this.onRefresh,
      required this.onRowTap,
      required this.isLoading,
      this.actionButtons,
      this.filtersButtons,
      this.charts,
      this.onSearch,
      this.onSort,
      this.onPageChanged,
      this.onShowQuantityChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const List<int> defaultCellsPerPage = [10, 25, 30];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(coolDataTableProvider.notifier).updateShowQuantity(
            quantity: cellsPerPage != null
                ? cellsPerPage!.first
                : defaultCellsPerPage.first,
            firstTime: true,
          );
    });
    ref.listen<CoolDataTableState>(coolDataTableProvider, (previous, next) {
      if (previous?.currentPage != next.currentPage) {
        onPageChanged?.call(next.currentPage);
      }
      if (previous?.showQuantity != next.showQuantity) {
        onShowQuantityChanged?.call(next.showQuantity);
      }
      if (previous?.sortColumnIndex != next.sortColumnIndex ||
          previous?.sortAscending != next.sortAscending) {
        if (next.sortColumnIndex != null) {
          ref
              .read(coolDataTableProvider.notifier)
              .updateCurrentPage(newCurrentPage: 1);
          onSort?.call(next.sortColumnIndex!, next.sortAscending);
        }
      }
    });

    if (headers.isEmpty && !isLoading) {
      return _buildError('Headers cannot be empty.');
    }

    return Container(
      height: context.height - MediaQuery.of(context).padding.top,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5EAF1)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A102A43),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeaderLabel(
            title: title ?? "",
            actionButtons: actionButtons,
            onSearch: onSearch,
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 0, horizontal: 10),
            child: charts != null ? Row(children: charts!) : null,
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            child: filtersButtons != null
                ? SingleChildScrollView(child: Row(children: filtersButtons!))
                : null,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final declaredColumnsWidth = headers.fold<double>(
                  0,
                  (total, header) => total + (header.width ?? 140),
                );
                final minimumTableWidth = headers.length > 6
                    ? declaredColumnsWidth + headers.length * 4 + 8
                    : constraints.maxWidth;
                final tableWidth = constraints.maxWidth > minimumTableWidth
                    ? constraints.maxWidth
                    : minimumTableWidth;

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: tableWidth,
                    child: Column(
                      children: [
                        _buildHeaders(headers, ref),
                        _buildRows(data, context, ref),
                        PaginatorDataTable(
                          data: data,
                          cellsPerPage: cellsPerPage ?? defaultCellsPerPage,
                          totalDocuments: totalDocuments ?? 0,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaders(List<RowHeader> headers, WidgetRef ref) {
    final tableState = ref.watch(coolDataTableProvider);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10),
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border(
          bottom: BorderSide(color: Colors.grey.withValues(alpha: .12)),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(left: isSelectable ? 40 : 0),
        child: Row(
          children: headers.asMap().entries.map((entry) {
            final index = entry.key;
            final header = entry.value;
            return RowHeader(
              title: header.title,
              style: header.style,
              color: header.color,
              width: header.width,
              alignment: header.alignment,
              isSorted: tableState.sortColumnIndex == index,
              ascending: tableState.sortAscending,
              onTap: () {
                ref
                    .read(coolDataTableProvider.notifier)
                    .toggleSort(columnIndex: index);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildRows(List<T> items, BuildContext context, WidgetRef ref) {
    final tableState = ref.watch(coolDataTableProvider);
    final quantity = tableState.showQuantity > 0
        ? tableState.showQuantity
        : (items.isEmpty ? 1 : items.length);
    final start = (tableState.currentPage - 1) * quantity;
    final visibleItems = totalDocuments != null &&
            totalDocuments! > items.length
        ? items
        : start >= items.length
            ? <T>[]
            : items.sublist(start, (start + quantity).clamp(0, items.length));
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: RefreshIndicator(
          onRefresh: () async {
            onRefresh?.call();
          },
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: 700),
            reverseDuration: Duration(milliseconds: 700),
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              reverseDuration: Duration(milliseconds: 300),
              child: !isLoading && data.isEmpty
                  ? Center(
                      key: ValueKey("data-table-empty"),
                      child: SingleChildScrollView(
                        child: SizedBox(
                          height: context.height -
                              MediaQuery.of(context).padding.top -
                              420,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 180,
                                child: Image(
                                    image: AssetImage(
                                        "assets/images/empty_data.webp")),
                              ),
                              Text("Sin resultados",
                                  style: GoogleFonts.poppins(
                                      fontSize: 16, color: Colors.grey))
                            ],
                          ),
                        ),
                      ),
                    )
                  : isLoading
                      ? Center(
                          key: ValueKey("data-table-loader"),
                          child: SizedBox(
                            height: context.height -
                                -MediaQuery.of(context).padding.top -
                                140,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(),
                              ],
                            ),
                          ),
                        )
                      : SizedBox(
                          key: ValueKey("data-table-${items.length}"),
                          height: context.height -
                              -MediaQuery.of(context).padding.top -
                              140,
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(vertical: 0),
                            itemCount: visibleItems.length,
                            itemBuilder: (context, index) {
                              final item = visibleItems[index];
                              final cells = buildRow(item);

                              return Material(
                                color: index % 2 == 0
                                    ? Colors.white
                                    : const Color(0xFFF8F8F8),
                                child: InkWell(
                                  onTap: () => onRowTap.call(item),
                                  hoverColor: Colors.transparent,
                                  splashColor: Colors.white24,
                                  highlightColor: Colors.white12,
                                  child: Row(
                                    children: [
                                      if (isSelectable)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10, horizontal: 10),
                                          child: const SimpleCheckButton(),
                                        ),
                                      Expanded(
                                        child: RowCellCreation(widgets: cells),
                                      ),
                                      Offstage(
                                        offstage: !(canEdit ?? false),
                                        child: const EditRow(),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            separatorBuilder: (_, __) => const Divider(
                              color: Color(0xFFF0F2F5),
                              height: 1,
                            ),
                          ),
                        ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: Colors.red, size: 40),
          const SizedBox(height: 10),
          Text(
            message,
            style: const TextStyle(color: Colors.red, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
