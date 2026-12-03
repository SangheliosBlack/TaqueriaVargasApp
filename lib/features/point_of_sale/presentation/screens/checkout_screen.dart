import 'package:flutter/material.dart';
import 'package:taqueria_vargas/features/point_of_sale/presentation/widgets/account_menu/menu.dart';

class CheckoutScreen extends StatelessWidget {
  static const String path = '/point-of-sale/checkout';

  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AccountMenu(width: double.infinity);
  }
}
