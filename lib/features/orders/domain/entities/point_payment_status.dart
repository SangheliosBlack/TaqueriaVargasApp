class PointPaymentStatus {
  final String orderId;
  final String pointOrderId;
  final String pointStatus;
  final String? pointStatusDetail;
  final String paymentStatus;

  const PointPaymentStatus({
    required this.orderId,
    required this.pointOrderId,
    required this.pointStatus,
    required this.pointStatusDetail,
    required this.paymentStatus,
  });

  bool get isPaid => paymentStatus == 'PAID';
  bool get isFinal =>
      isPaid ||
      const {'FAILED', 'CANCELLED', 'EXPIRED'}.contains(paymentStatus);
}
