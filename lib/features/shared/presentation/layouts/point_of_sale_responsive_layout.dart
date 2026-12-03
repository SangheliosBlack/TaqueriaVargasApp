import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taqueria_vargas/features/shared/presentation/layouts/point_of_sale_layout.dart';
import 'package:taqueria_vargas/features/shared/presentation/layouts/point_of_sale_mobile_layout.dart';

class PointOfSaleResponsiveLayout extends ConsumerWidget {
  final Widget child;

  const PointOfSaleResponsiveLayout({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) {
          return PointOfSaleMobileLayout(child: child);
        }

        return PointOfSaleLayout(child: child);
      },
    );
  }
}
