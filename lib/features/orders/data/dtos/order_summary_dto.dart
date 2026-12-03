import 'package:taqueria_vargas/features/orders/domain/entities/order_summary_entity.dart';

class OrderSummaryDto {
  final String id;
  final String folio;
  final String type;
  final String status;
  final String paymentStatus;
  final double total;
  final DateTime createdAt;
  final String customerName;
  final int itemCount;

  const OrderSummaryDto({
    required this.id,
    required this.folio,
    required this.type,
    required this.status,
    required this.paymentStatus,
    required this.total,
    required this.createdAt,
    required this.customerName,
    required this.itemCount,
  });

  factory OrderSummaryDto.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'];
    final items = json['items'];
    final customerMap = customer is Map<String, dynamic> ? customer : null;
    final itemList = items is List ? items : const [];

    return OrderSummaryDto(
      id: json['id']?.toString() ?? '',
      folio: json['folio']?.toString() ?? '',
      type: json['type']?.toString() ?? 'TAKEAWAY',
      status: json['status']?.toString() ?? 'PENDING',
      paymentStatus: json['paymentStatus']?.toString() ?? 'PENDING',
      total: (json['total'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      customerName: customerMap?['nombre']?.toString() ??
          customerMap?['name']?.toString() ??
          'Mostrador',
      itemCount: itemList.length,
    );
  }

  OrderSummaryEntity toEntity() => OrderSummaryEntity(
        id: id,
        folio: folio,
        type: type,
        status: status,
        paymentStatus: paymentStatus,
        total: total,
        createdAt: createdAt,
        customerName: customerName,
        itemCount: itemCount,
      );
}
