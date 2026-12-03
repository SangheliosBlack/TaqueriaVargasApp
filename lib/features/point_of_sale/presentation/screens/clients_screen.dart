import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kr_pull_down_button/pull_down_button.dart';
import 'package:taqueria_vargas/features/customers/application/application.dart';
import 'package:taqueria_vargas/features/customers/domain/domain.dart';
import 'package:taqueria_vargas/core/core.dart';
import 'package:taqueria_vargas/features/customers/presentation/screens/new_client_screen.dart';
import 'package:taqueria_vargas/features/shared/presentation/providers/cool_data_table.dart/cool_data_table_provider.dart'
    as table_provider;
import '../../../shared/presentation/widgets/data_table/cool_data_table.dart';
import '../../../shared/presentation/widgets/data_table/row/row.dart';

class ClientsScreen extends ConsumerWidget {
  static const String path = "/point-of-sale/clients";

  const ClientsScreen({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final customerState = ref.watch(customersProvider);
    final tableState = ref.watch(table_provider.coolDataTableProvider);
    final search = tableState.searchText.trim().toLowerCase();
    final customers = customerState.customerList.values.where((client) {
      if (search.isEmpty) return true;
      return [
        client.customerCode,
        client.fullName,
        client.phone,
        client.email,
      ]
          .whereType<String>()
          .any((value) => value.toLowerCase().contains(search));
    }).toList()
      ..sort((a, b) {
        final comparison = switch (tableState.sortColumnIndex) {
          0 => (a.customerCode ?? '').compareTo(b.customerCode ?? ''),
          1 => (a.fullName ?? '').compareTo(b.fullName ?? ''),
          4 => a.loyaltyPoints.compareTo(b.loyaltyPoints),
          _ => (a.createdAt ?? DateTime(1900))
              .compareTo(b.createdAt ?? DateTime(1900)),
        };
        return tableState.sortAscending ? comparison : -comparison;
      });

    return Container(
      color: AppTheme.backgroundColor,
      child: CoolDataTable<CustomerEntity>(
        title: "Clientes",
        isLoading: customerState.isLoading,
        data: customers,
        cellsPerPage: [20, 30, 50, 100],
        totalDocuments: customers.length,
        onSearch: (value) => ref
            .read(table_provider.coolDataTableProvider.notifier)
            .updateSearch(value: value),
        onRefresh: () =>
            ref.read(customersProvider.notifier).fetchAllCustomers(),
        actionButtons: [
          IconButton(
            tooltip: 'Registrar cliente',
            onPressed: () => context.push(AddNewClientScreen.path),
            icon: const Icon(Icons.person_add_alt_1),
          ),
        ],
        onRowTap: (CustomerEntity item) {
          _showClientDetails(context, ref, item);
        },
        headers: [
          RowHeader(
            title: 'Código',
            alignment: Alignment.centerLeft,
            width: 90,
          ),
          RowHeader(title: 'Nombre', alignment: Alignment.centerLeft),
          RowHeader(
            title: 'Teléfono',
            alignment: Alignment.centerLeft,
            width: 130,
          ),
          RowHeader(
            title: 'Correo',
            alignment: Alignment.centerLeft,
          ),
          RowHeader(
            width: 100,
            title: 'Puntos',
            alignment: Alignment.centerLeft,
          ),
          RowHeader(
            width: 130,
            title: 'Registrado',
            alignment: Alignment.centerLeft,
          ),
          RowHeader(
            width: 48,
            title: '',
            alignment: Alignment.center,
          ),
        ],
        buildRow: (CustomerEntity client) {
          return [
            RowCell(
              width: 90,
              text: client.customerCode ?? '----',
            ),
            RowCell(
              text: client.fullName ?? "",
            ),
            RowCell(
              width: 130,
              text: client.formattedPhone,
            ),
            RowCell(text: client.email ?? ""),
            RowCell(
              width: 100,
              text: client.loyaltyPoints.toString(),
            ),
            RowCell(
              width: 130,
              text: client.createdAt?.toString().substring(0, 10) ?? '',
            ),
            _clientActions(context, ref, client),
          ];
        },
      ),
    );
  }

  Widget _clientActions(
    BuildContext context,
    WidgetRef ref,
    CustomerEntity client,
  ) {
    return SizedBox(
      width: 48,
      child: PullDownButton(
        position: PullDownMenuPosition.under,
        itemBuilder: (menuContext) => [
          PullDownMenuItem(
            title: 'Ver detalle',
            icon: Icons.visibility_outlined,
            onTap: () => _showClientDetails(context, ref, client),
          ),
          PullDownMenuItem(
            title: 'Editar',
            icon: Icons.edit_outlined,
            onTap: () => _editClient(context, ref, client),
          ),
          PullDownMenuItem(
            title: 'Desactivar',
            icon: Icons.person_off_outlined,
            isDestructive: true,
            onTap: () => _deactivateClient(context, ref, client),
          ),
        ],
        buttonBuilder: (buttonContext, showMenu) => IconButton(
          onPressed: showMenu,
          icon: const Icon(Icons.more_vert, size: 20),
          color: AppTheme.primary,
          tooltip: 'Acciones del cliente',
        ),
      ),
    );
  }
}

void _showClientDetails(
    BuildContext context, WidgetRef ref, CustomerEntity client) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 700),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 20),
          child: FutureBuilder<DataState<CustomerOrdersResult>>(
            future: client.id == null
                ? null
                : ref
                    .read(customersProvider.notifier)
                    .fetchCustomerOrders(id: client.id!),
            builder: (context, snapshot) {
              final result = snapshot.data;
              final history = result is DataSuccess<CustomerOrdersResult>
                  ? result.data
                  : null;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: .1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person_outline_rounded,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Detalle del cliente',
                              style: GoogleFonts.poppins(
                                color: Colors.black87,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              client.fullName ?? 'Sin nombre',
                              style: GoogleFonts.poppins(
                                color: Colors.black45,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close_rounded),
                        color: Colors.black45,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primary,
                          AppTheme.primary.withValues(alpha: .78),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .18),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            _clientInitials(client.fullName),
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                client.fullName ?? 'Sin nombre',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Código ${client.customerCode ?? 'Sin código'}',
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withValues(alpha: .8),
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _clientStatusBadge(true),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Información',
                    style: GoogleFonts.poppins(
                      color: Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _clientInfoCard(
                          Icons.phone_outlined,
                          'Teléfono',
                          client.formattedPhone,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _clientInfoCard(
                          Icons.stars_outlined,
                          'Puntos',
                          client.loyaltyPoints.toString(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _clientInfoCard(
                    Icons.email_outlined,
                    'Correo',
                    client.email?.isNotEmpty == true
                        ? client.email!
                        : 'Sin correo',
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Resumen de compras',
                    style: GoogleFonts.poppins(
                      color: Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Center(child: CircularProgressIndicator())
                  else if (history != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _clientInfoCard(
                            Icons.receipt_long_outlined,
                            'Órdenes pagadas',
                            history.totalOrders.toString(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _clientInfoCard(
                            Icons.payments_outlined,
                            'Total gastado',
                            '\$${history.totalSpent.toStringAsFixed(2)}',
                          ),
                        ),
                      ],
                    ),
                    if (history.orders.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Últimas órdenes',
                        style: GoogleFonts.poppins(
                          color: Colors.black87,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 130,
                        child: ListView(
                          children:
                              history.orders.map(_clientOrderTile).toList(),
                        ),
                      ),
                    ],
                  ] else
                    Text(
                      'No fue posible cargar el historial.',
                      style: GoogleFonts.poppins(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => _editClient(context, ref, client),
                        child: const Text('Editar'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () =>
                            _deactivateClient(context, ref, client),
                        child: const Text('Desactivar'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Cerrar'),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

String _clientInitials(String? name) {
  final parts = (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) {
    return parts.first
        .substring(0, parts.first.length.clamp(1, 2))
        .toUpperCase();
  }
  return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
}

Widget _clientStatusBadge(bool? active) {
  final isActive = active != false;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      isActive ? 'Cliente activo' : 'Cliente inactivo',
      style: GoogleFonts.poppins(
        color: Colors.white,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

Widget _clientInfoCard(IconData icon, String label, String value) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE7ECF2)),
    ),
    child: Row(
      children: [
        Icon(icon, size: 19, color: AppTheme.primary),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: Colors.black45,
                  fontSize: 10,
                ),
              ),
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: Colors.black87,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _clientOrderTile(CustomerOrderEntity order) {
  return ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.receipt_long_outlined, size: 18),
    title: Text(
      order.folio,
      style: GoogleFonts.poppins(
        color: Colors.black87,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),
    subtitle: Text(
      '${order.paymentStatus} · ${order.createdAt?.toString().substring(0, 10) ?? ''}',
      style: GoogleFonts.poppins(color: Colors.black54, fontSize: 10),
    ),
    trailing: Text(
      '\$${order.total.toStringAsFixed(2)}',
      style: GoogleFonts.poppins(
        color: AppTheme.primary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

Future<void> _editClient(
  BuildContext context,
  WidgetRef ref,
  CustomerEntity client,
) async {
  final nameController = TextEditingController(text: client.fullName);
  final phoneController = TextEditingController(text: client.phone);
  final emailController = TextEditingController(text: client.email);
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Editar cliente'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre')),
          TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Teléfono')),
          TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Correo')),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar')),
        FilledButton(
          onPressed: () async {
            final ok = await ref.read(customersProvider.notifier).editCustomer(
                  client: client,
                  request: CreateCustomerRequestDto(
                    fullName: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                    email: emailController.text.trim(),
                    address: client.address ?? '',
                    references: client.references ?? '',
                  ),
                );
            if (dialogContext.mounted) Navigator.pop(dialogContext, ok);
          },
          child: const Text('Guardar'),
        ),
      ],
    ),
  );
  nameController.dispose();
  phoneController.dispose();
  emailController.dispose();
  if (result == true && context.mounted) {
    Navigator.of(context).pop();
  }
}

Future<void> _deactivateClient(
  BuildContext context,
  WidgetRef ref,
  CustomerEntity client,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Desactivar cliente'),
      content: const Text('El cliente dejará de aparecer en la lista activa.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar')),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Desactivar'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final ok = await ref
      .read(customersProvider.notifier)
      .deactivateCustomer(client: client);
  if (!context.mounted) return;
  if (ok) {
    Navigator.of(context).pop();
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No fue posible desactivar el cliente.')),
    );
  }
}
