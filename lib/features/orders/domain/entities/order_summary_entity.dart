import 'package:taqueria_vargas/core/resources/mappable.dart';

class OrderSummaryEntity extends Mappable {
  final String id;
  final String folio;
  final String type;
  final String status;
  final String paymentStatus;
  final double total;
  final DateTime createdAt;
  final String customerName;
  final int itemCount;

  OrderSummaryEntity({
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

  @override
  Map<String, dynamic> toMap() => {
        'id': id,
        'folio': folio,
        'type': type,
        'status': status,
        'paymentStatus': paymentStatus,
        'total': total,
        'createdAt': createdAt.toIso8601String(),
        'customerName': customerName,
        'itemCount': itemCount,
      };
}
