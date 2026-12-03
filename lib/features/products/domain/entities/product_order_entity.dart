class ProductOrderEntity {
  String id;
  int complements;
  int quantity;

  ProductOrderEntity({
    required this.id,
    required this.complements,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
        "productId": id,
        "note": "",
        "quantity": quantity,
      };
}
