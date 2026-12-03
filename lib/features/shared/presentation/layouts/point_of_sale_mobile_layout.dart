import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taqueria_vargas/core/config/themes/main_theme.dart';
import 'package:taqueria_vargas/features/auth/presentation/providers/auth_provider.dart';
import 'package:taqueria_vargas/features/employees/presentation/screens/employees_screen.dart';
import 'package:taqueria_vargas/features/orders/presentation/screens/orders_screen.dart';
import 'package:taqueria_vargas/features/point_of_sale/presentation/screens/clients_screen.dart';
import 'package:taqueria_vargas/features/point_of_sale/presentation/screens/checkout_screen.dart';
import 'package:taqueria_vargas/features/point_of_sale/presentation/screens/po_home_screen.dart';
import 'package:taqueria_vargas/features/reports/presentation/screens/orders_admin_screen.dart';
import 'package:taqueria_vargas/features/reports/presentation/screens/reports_screen.dart';
import 'package:taqueria_vargas/features/table_management/presentation/screens/table_management_screen.dart';

class PointOfSaleMobileLayout extends ConsumerWidget {
  final Widget child;

  const PointOfSaleMobileLayout({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final isCheckout = location == CheckoutScreen.path;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text(
          _titleForLocation(location),
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: isCheckout
            ? IconButton(
                onPressed: context.pop,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      drawer: Drawer(
        width: 292,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(top: 26, bottom: 20),
            children: [
              _profileHeader(ref),
              const Divider(height: 32, color: Color(0xFFE9E9E9)),
              _navigationTile(
                ref,
                context,
                icon: Icons.point_of_sale_outlined,
                label: 'Punto de venta',
                path: PoHomeScreen.path,
              ),
              _navigationTile(
                ref,
                context,
                icon: Icons.receipt_long_outlined,
                label: 'Ventas',
                path: OrdersScreen.path,
              ),
              _navigationTile(
                ref,
                context,
                icon: Icons.people_outline,
                label: 'Clientes',
                path: ClientsScreen.path,
              ),
              _navigationTile(
                ref,
                context,
                icon: Icons.badge_outlined,
                label: 'Empleados',
                path: EmployeesScreen.path,
              ),
              _navigationTile(
                ref,
                context,
                icon: Icons.calendar_month_outlined,
                label: 'Turnos',
                path: ReportsScreen.path,
              ),
              _navigationTile(
                ref,
                context,
                icon: Icons.table_restaurant_outlined,
                label: 'Mi espacio',
                path: TableManagementScreen.path,
              ),
              _navigationTile(
                ref,
                context,
                icon: Icons.assessment_outlined,
                label: 'Mi negocio',
                path: OrdersAdminScreen.path,
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: child,
        ),
      ),
    );
  }

  Widget _profileHeader(WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final role = user?.posInfo?.name ??
        (user?.roles.isNotEmpty == true ? user!.roles.first.description : '');

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 2),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: .12),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/example.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? 'Usuario',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  role,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navigationTile(
    WidgetRef ref,
    BuildContext context, {
    required IconData icon,
    required String label,
    required String path,
  }) {
    final isActive = GoRouterState.of(context).uri.path == path;
    final user = ref.read(authProvider).user;
    if (user != null && !user.hasAcces(path: path)) {
      return const SizedBox.shrink();
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Icon(
        icon,
        color: isActive ? AppTheme.primary : Colors.black54,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isActive ? AppTheme.primary : Colors.black87,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      selected: isActive,
      selectedTileColor: const Color(0xFFEAEAEA),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      onTap: () {
        Navigator.of(context).pop();
        if (!isActive) context.go(path);
      },
    );
  }

  String _titleForLocation(String location) {
    if (location == CheckoutScreen.path) return 'Confirmar compra';
    if (location == OrdersScreen.path) return 'Ventas';
    if (location == ClientsScreen.path) return 'Clientes';
    if (location == EmployeesScreen.path) return 'Empleados';
    if (location == ReportsScreen.path) return 'Turnos';
    if (location == TableManagementScreen.path) return 'Mi espacio';
    if (location == OrdersAdminScreen.path) return 'Mi negocio';
    return 'Punto de venta';
  }
}
