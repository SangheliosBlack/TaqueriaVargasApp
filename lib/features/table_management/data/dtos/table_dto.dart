import '../../domain/entities/table_entity.dart';

class TableDto {
  final String id;
  final String name;
  final int capacity;
  final double x;
  final double y;
  final String? zoneId;
  final String shape;
  final String status;

  const TableDto({
    required this.id,
    required this.name,
    required this.capacity,
    required this.x,
    required this.y,
    this.zoneId,
    this.shape = 'round',
    this.status = 'AVAILABLE',
  });

  factory TableDto.fromJson(Map<String, dynamic> json) {
    dynamic first(List<String> keys) {
      for (final key in keys) {
        if (json[key] != null) return json[key];
      }
      return null;
    }

    return TableDto(
      id: '${first(['id', '_id']) ?? ''}',
      name: '${first(['name', 'label', 'number']) ?? 'Mesa'}',
      capacity:
          int.tryParse('${first(['capacity', 'seats', 'persons']) ?? 4}') ?? 4,
      x: _normalize(
        double.tryParse(
              '${first([
                        'x',
                        'positionX',
                        'posX'
                      ]) ?? (json['position'] is Map ? json['position']['x'] : 40)}',
            ) ??
            40,
        1100,
      ),
      y: _normalize(
        double.tryParse(
              '${first([
                        'y',
                        'positionY',
                        'posY'
                      ]) ?? (json['position'] is Map ? json['position']['y'] : 40)}',
            ) ??
            40,
        650,
      ),
      zoneId: first(['zoneId', 'zone_id'])?.toString(),
      shape: '${first(['shape']) ?? 'round'}',
      status: '${first(['status']) ?? 'AVAILABLE'}',
    );
  }

  TableEntity toEntity() => TableEntity(
        id: id,
        name: name,
        capacity: capacity,
        x: x,
        y: y,
        zoneId: zoneId,
        shape: shape,
        status: status,
      );

  static double _normalize(double value, double legacySize) {
    return value > 1 ? (value / legacySize).clamp(0, 1) : value.clamp(0, 1);
  }
}
