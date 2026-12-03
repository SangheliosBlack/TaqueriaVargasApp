class CustomerOrderEntity {
  final String id;
  final String folio;
  final double total;
  final String status;
  final String paymentStatus;
  final DateTime? createdAt;

  const CustomerOrderEntity({
    required this.id,
    required this.folio,
    required this.total,
    required this.status,
    required this.paymentStatus,
    this.createdAt,
  });
}

class CustomerOrdersResult {
  final List<CustomerOrderEntity> orders;
  final int totalOrders;
  final double totalSpent;

  const CustomerOrdersResult({
    required this.orders,
    required this.totalOrders,
    required this.totalSpent,
  });
}
