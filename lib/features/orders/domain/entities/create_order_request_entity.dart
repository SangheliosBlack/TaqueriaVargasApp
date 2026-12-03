import 'package:taqueria_vargas/features/products/domain/entities/product_order_entity.dart';

class CreateOrderRequestEntity {
  String type;
  String? customerId;
  List<ProductOrderEntity> items;
  String note;

  CreateOrderRequestEntity(
      {this.type = 'TAKEAWAY',
      required this.customerId,
      required this.items,
      required this.note});

  Map<String, dynamic> toJson() => {
        "type": type,
        "customerId": customerId,
        "items": items.map((x) => x.toJson()).toList(),
        "note": note
      };
}
