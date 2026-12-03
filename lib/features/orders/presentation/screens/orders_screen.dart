import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kr_pull_down_button/pull_down_button.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqueria_vargas/core/config/themes/main_theme.dart';
import 'package:taqueria_vargas/core/utils/dates/dates_format.dart';
import 'package:taqueria_vargas/features/orders/application/providers/providers.dart';
import 'package:taqueria_vargas/features/orders/domain/entities/order_summary_entity.dart';
import 'package:taqueria_vargas/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:taqueria_vargas/features/orders/domain/entities/sales_state.dart';
import 'package:taqueria_vargas/features/orders/presentation/widgets/buttons/scan_qr_button.dart';
import 'package:taqueria_vargas/features/shared/presentation/widgets/data_table/cool_data_table.dart';
import 'package:taqueria_vargas/features/shared/presentation/widgets/data_table/row/row.dart';
import 'package:taqueria_vargas/features/shared/presentation/providers/cool_data_table.dart/cool_data_table_provider.dart'
    show coolDataTableProvider;

class OrdersScreen extends ConsumerStatefulWidget {
  static const String path = '/point-of-sale/sales';

  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  static const _statusLabels = {
    'PENDING': 'Pendiente',
    'SENT_TO_KITCHEN': 'Enviada a cocina',
    'PREPARING': 'Preparando',
    'READY': 'Lista',
    'DELIVERED': 'Entregada',
    'CANCELLED': 'Cancelada',
    'PAID': 'Pagada',
    'FAILED': 'Fallida',
    'REFUNDED': 'Reembolsada',
  };
  final Set<String> _statusFilters = <String>{};
  bool _initialFetchRequested = false;

  String? get _statusQuery =>
      _statusFilters.isEmpty ? null : _statusFilters.join(',');
  @override
  void initState() {
    super.initState();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PENDING':
      case 'SENT_TO_KITCHEN':
        return AppTheme.primary;
      case 'READY':
      case 'DELIVERED':
        return Colors.green;
      case 'PREPARING':
        return Colors.orange;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  String _statusLabel(String status) {
    return _statusLabels[status] ?? status;
  }

  Widget _statusCell(String value) {
    final color = _statusColor(value);
    return Text(
      _statusLabel(value),
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.poppins(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(ordersProvider);
    final orders = ordersState.orderSummaries;
    if (!_initialFetchRequested && !ordersState.isLoading) {
      _initialFetchRequested = true;
      Future.microtask(
        () => ref.read(ordersProvider.notifier).fetchAllOrders(
              status: _statusQuery,
            ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) {
          return _buildMobileView(context, ordersState, orders);
        }

        return _buildTableView(ordersState, orders);
      },
    );
  }

  Widget _buildTableView(
    OrdersState ordersState,
    List<OrderSummaryEntity> orders,
  ) {
    return Container(
      color: AppTheme.backgroundColor,
      child: CoolDataTable<OrderSummaryEntity>(
        title: 'Ventas',
        data: orders,
        onSearch: (value) {
          ref.read(coolDataTableProvider.notifier).updateSearch(value: value);
          ref
              .read(ordersProvider.notifier)
              .fetchAllOrders(status: _statusQuery);
        },
        onSort: (_, __) => ref.read(ordersProvider.notifier).fetchAllOrders(
              status: _statusQuery,
            ),
        onPageChanged: (page) =>
            ref.read(ordersProvider.notifier).fetchAllOrders(
                  page: page,
                  limit: ref.read(coolDataTableProvider).showQuantity > 0
                      ? ref.read(coolDataTableProvider).showQuantity
                      : 20,
                  status: _statusQuery,
                ),
        onShowQuantityChanged: (limit) =>
            ref.read(ordersProvider.notifier).fetchAllOrders(
                  limit: limit,
                  status: _statusQuery,
                ),
        filtersButtons: [
          Row(
            children: [
              _statusDropdown(),
              ..._statusFilters.map(_selectedStatusPill),
            ],
          ),
        ],
        onRefresh: () => ref
            .read(ordersProvider.notifier)
            .refresFetchAllOrders(status: _statusQuery),
        onRowTap: (_) {},
        cellsPerPage: const [20, 30, 50, 100],
        totalDocuments: ordersState.totalDocuments,
        actionButtons: [ScanQrButton()],
        headers: const [
          RowHeader(
              title: 'Folio', width: 150, alignment: Alignment.centerLeft),
          RowHeader(title: 'Cliente', alignment: Alignment.centerLeft),
          RowHeader(title: 'Tipo', width: 110, alignment: Alignment.centerLeft),
          RowHeader(title: 'Productos', width: 90, alignment: Alignment.center),
          RowHeader(
              title: 'Total', width: 100, alignment: Alignment.centerLeft),
          RowHeader(
              title: 'Estado', width: 150, alignment: Alignment.centerLeft),
          RowHeader(title: 'Pago', width: 110, alignment: Alignment.centerLeft),
          RowHeader(
              title: 'Fecha', width: 150, alignment: Alignment.centerLeft),
          RowHeader(title: '', width: 48, alignment: Alignment.center),
        ],
        buildRow: (order) => [
          RowCell(width: 150, text: order.folio),
          RowCell(text: order.customerName),
          RowCell(width: 110, text: order.type),
          RowCell(
            width: 90,
            text: order.itemCount.toString(),
            alignment: Alignment.center,
          ),
          RowCell(width: 100, text: '\$ ${order.total.toStringAsFixed(2)}'),
          SizedBox(width: 150, child: _statusCell(order.status)),
          SizedBox(width: 110, child: _statusCell(order.paymentStatus)),
          RowCell(
            width: 150,
            text: DatesFormat(order.createdAt).formatoFechaHora,
          ),
          _orderActions(order.folio),
        ],
        isLoading: ordersState.isLoading,
      ),
    );
  }

  Widget _buildMobileView(
    BuildContext context,
    OrdersState ordersState,
    List<OrderSummaryEntity> orders,
  ) {
    final tableState = ref.watch(coolDataTableProvider);
    final quantity = tableState.showQuantity > 0 ? tableState.showQuantity : 20;
    final totalPages = ordersState.totalDocuments == 0
        ? 1
        : (ordersState.totalDocuments / quantity).ceil();

    return Container(
      color: AppTheme.backgroundColor,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Row(
              children: [
                Expanded(child: _mobileSearchField()),
                const SizedBox(width: 8),
                _mobileRefreshButton(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                Expanded(child: _statusDropdown()),
                if (_statusFilters.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _activeFilterCount(),
                ],
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref
                    .read(ordersProvider.notifier)
                    .refresFetchAllOrders(status: _statusQuery);
              },
              child: ordersState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : orders.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 120),
                            Center(
                              child: Text(
                                'No hay ventas para mostrar',
                                style: GoogleFonts.poppins(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: orders.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) => _mobileOrderCard(
                            context,
                            orders[index],
                          ),
                        ),
            ),
          ),
          _mobilePagination(
            currentPage: tableState.currentPage,
            totalPages: totalPages,
            quantity: quantity,
          ),
        ],
      ),
    );
  }

  Widget _mobileSearchField() {
    return TextField(
      onSubmitted: (value) {
        ref.read(coolDataTableProvider.notifier).updateSearch(value: value);
        ref.read(ordersProvider.notifier).fetchAllOrders(status: _statusQuery);
      },
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Buscar folio o cliente',
        hintStyle: GoogleFonts.poppins(
          color: Colors.black38,
          fontSize: 13,
        ),
        prefixIcon: const Icon(Icons.search, size: 21),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5EAF1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5EAF1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.primary, width: 1.3),
        ),
      ),
    );
  }

  Widget _mobileRefreshButton() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => ref
            .read(ordersProvider.notifier)
            .refresFetchAllOrders(status: _statusQuery),
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(Icons.refresh_rounded, color: AppTheme.primary),
        ),
      ),
    );
  }

  Widget _activeFilterCount() {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.filter_list_rounded, size: 16, color: AppTheme.primary),
          const SizedBox(width: 5),
          Text(
            '${_statusFilters.length}',
            style: GoogleFonts.poppins(
              color: AppTheme.primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mobileOrderCard(
    BuildContext context,
    OrderSummaryEntity order,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5EAF1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openOrderDetail(context, order),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Expanded(child: _mobilePreviewRow(order)),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openOrderDetail(
    BuildContext context,
    OrderSummaryEntity order,
  ) async {
    final detail =
        await ref.read(ordersProvider.notifier).fetchOrderById(order.id);
    if (!context.mounted) return;

    if (detail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No fue posible cargar el detalle.')),
      );
      return;
    }

    context.push(OrderDetail.path, extra: detail);
  }

  Widget _mobilePreviewRow(OrderSummaryEntity order) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF1FF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.receipt_long_rounded,
            color: Color(0xFF245BE8),
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.folio,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: Colors.black87,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  order.type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF245BE8),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 1,
          height: 62,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          color: const Color(0xFFE5EAF1),
        ),
        SizedBox(
          width: 76,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  color: Colors.black54,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '\$${order.total.toStringAsFixed(2)}',
                maxLines: 1,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF245BE8),
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mobilePagination({
    required int currentPage,
    required int totalPages,
    required int quantity,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5EAF1))),
      ),
      child: Row(
        children: [
          Text(
            'Mostrando $quantity',
            style: GoogleFonts.poppins(fontSize: 11, color: Colors.black54),
          ),
          const Spacer(),
          IconButton(
            onPressed: currentPage > 1
                ? () {
                    ref
                        .read(coolDataTableProvider.notifier)
                        .updateCurrentPage(newCurrentPage: currentPage - 1);
                    ref.read(ordersProvider.notifier).fetchAllOrders(
                          page: currentPage - 1,
                          limit: quantity,
                          status: _statusQuery,
                        );
                  }
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            '$currentPage / $totalPages',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          IconButton(
            onPressed: currentPage < totalPages
                ? () {
                    ref
                        .read(coolDataTableProvider.notifier)
                        .updateCurrentPage(newCurrentPage: currentPage + 1);
                    ref.read(ordersProvider.notifier).fetchAllOrders(
                          page: currentPage + 1,
                          limit: quantity,
                          status: _statusQuery,
                        );
                  }
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _statusDropdown() {
    const statuses = [
      ('PENDING', 'Pendiente'),
      ('SENT_TO_KITCHEN', 'Enviada a cocina'),
      ('PREPARING', 'Preparando'),
      ('READY', 'Lista'),
      ('DELIVERED', 'Entregada'),
      ('CANCELLED', 'Cancelada'),
    ];
    final selectedLabel = _statusFilters.isEmpty
        ? 'Todos'
        : _statusFilters.length == 1
            ? '1 seleccionado'
            : '${_statusFilters.length} seleccionados';
    final hasSelectedStatuses = _statusFilters.isNotEmpty;

    return Padding(
      padding: EdgeInsets.zero,
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          value: null,
          customButton: Container(
            width: 220,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              gradient: hasSelectedStatuses
                  ? LinearGradient(
                      colors: [
                        AppTheme.primary,
                        AppTheme.primary.withValues(alpha: 0.7),
                      ],
                    )
                  : null,
              color: hasSelectedStatuses ? null : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: hasSelectedStatuses
                    ? Colors.transparent
                    : AppTheme.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text.rich(
                  TextSpan(
                    text: 'Estatus:',
                    style: GoogleFonts.poppins(
                      color:
                          hasSelectedStatuses ? Colors.white : AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
                const Spacer(),
                Text.rich(
                  TextSpan(
                    text: selectedLabel,
                    style: GoogleFonts.poppins(
                      color:
                          hasSelectedStatuses ? Colors.white : AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: hasSelectedStatuses ? Colors.white : AppTheme.primary,
                ),
              ],
            ),
          ),
          items: [
            _statusMenuItem(value: '', label: 'Todos'),
            ...statuses.map(
              (status) => _statusMenuItem(
                value: status.$1,
                label: status.$2,
              ),
            ),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              if (value.isEmpty) {
                _statusFilters.clear();
              } else if (_statusFilters.contains(value)) {
                _statusFilters.remove(value);
              } else {
                _statusFilters.add(value);
              }
            });
            ref
                .read(ordersProvider.notifier)
                .fetchAllOrders(status: _statusQuery);
          },
          dropdownStyleData: DropdownStyleData(
            width: 220,
            maxHeight: 320,
            offset: const Offset(0, -12),
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.primary.withValues(alpha: 0.12),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
          ),
          menuItemStyleData: const MenuItemStyleData(
            height: 42,
            padding: EdgeInsets.symmetric(horizontal: 12),
          ),
        ),
      ),
    );
  }

  DropdownMenuItem<String> _statusMenuItem({
    required String value,
    required String label,
  }) {
    final selected =
        value.isEmpty ? _statusFilters.isEmpty : _statusFilters.contains(value);
    final enabled = value.isNotEmpty || _statusFilters.isEmpty;
    return DropdownMenuItem<String>(
      value: value,
      enabled: enabled,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            Icon(
              selected ? Icons.check_box : Icons.check_box_outline_blank,
              color: !enabled
                  ? Colors.grey.withValues(alpha: 0.45)
                  : selected
                      ? AppTheme.primary
                      : Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: enabled ? Colors.black87 : Colors.grey,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectedStatusPill(String status) {
    final label = _statusLabels[status] ?? status;
    return Container(
      height: 40,
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.only(left: 16, right: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        gradient: LinearGradient(
          colors: [
            AppTheme.primary,
            AppTheme.primary.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Row(
        spacing: 4,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w300,
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() => _statusFilters.remove(status));
              ref
                  .read(ordersProvider.notifier)
                  .fetchAllOrders(status: _statusQuery);
            },
            child: const SizedBox(
              width: 16,
              height: 24,
              child: Center(
                child: Icon(
                  Icons.cancel_rounded,
                  color: Colors.white,
                  size: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderActions(String folio) {
    return SizedBox(
      width: 48,
      child: PullDownButton(
        position: PullDownMenuPosition.under,
        itemBuilder: (context) => [
          PullDownMenuItem(
            title: 'Copiar folio',
            icon: Icons.copy_outlined,
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: folio));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Folio copiado')),
              );
            },
          ),
        ],
        buttonBuilder: (context, showMenu) => IconButton(
          onPressed: showMenu,
          icon: const Icon(Icons.more_vert, size: 20),
          color: AppTheme.primary,
          tooltip: 'Acciones de la orden',
        ),
      ),
    );
  }
}
