class TableEntity {
  final String id;
  final String name;
  final int capacity;
  final double x;
  final double y;
  final String? zoneId;
  final String shape;
  final String status;

  const TableEntity({
    required this.id,
    required this.name,
    required this.capacity,
    required this.x,
    required this.y,
    this.zoneId,
    this.shape = 'round',
    this.status = 'AVAILABLE',
  });

  TableEntity copyWith({double? x, double? y, String? shape}) => TableEntity(
        id: id,
        name: name,
        capacity: capacity,
        x: x ?? this.x,
        y: y ?? this.y,
        zoneId: zoneId,
        shape: shape ?? this.shape,
        status: status,
      );
}
