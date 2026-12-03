import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taqueria_vargas/features/products/application/providers/product_provider.dart';
import 'package:taqueria_vargas/features/point_of_sale/application/providers/order_cart/order_cart_provider.dart';
import 'package:taqueria_vargas/features/point_of_sale/presentation/screens/checkout_screen.dart';
import 'package:taqueria_vargas/features/point_of_sale/presentation/widgets/widgets.dart';
import 'package:taqueria_vargas/core/config/themes/main_theme.dart';

class PoHomeScreen extends ConsumerWidget {
  static const String path = "/point-of-sale";

  const PoHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) {
          return _MobilePointOfSaleView(ref: ref);
        }

        return _TabletPointOfSaleView(ref: ref);
      },
    );
  }
}

class _TabletPointOfSaleView extends StatelessWidget {
  final WidgetRef ref;

  const _TabletPointOfSaleView({required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('poScreen'),
      child: Row(
        spacing: 15,
        children: [
          Expanded(child: _ProductCatalog(ref: ref)),
          const AccountMenu(),
        ],
      ),
    );
  }
}

class _MobilePointOfSaleView extends StatelessWidget {
  final WidgetRef ref;

  const _MobilePointOfSaleView({required this.ref});

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(orderCartProvider);
    final itemCount = cart.productList.values
        .fold(0, (total, product) => total + product.quantity);

    return Stack(
      children: [
        _ProductCatalog(ref: ref),
        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: FilledButton.icon(
            onPressed: () => context.push(CheckoutScreen.path),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: Text(
              itemCount == 0
                  ? 'Ver cuenta'
                  : 'Ver cuenta · $itemCount productos · \$${cart.calculateTotalAmount().toStringAsFixed(2)}',
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductCatalog extends StatelessWidget {
  final WidgetRef ref;

  const _ProductCatalog({required this.ref});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () =>
                ref.read(productsProvider.notifier).fetchAllProducts(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.only(bottom: 90),
              child: const Column(
                spacing: 10,
                children: [
                  CategoryList(),
                  ProductsWidget(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
