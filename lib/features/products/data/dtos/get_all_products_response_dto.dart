import 'package:taqueria_vargas/features/products/data/dtos/dtos.dart';

class GetAllProductsResponseDto {
  final List<CategoryDto> products;

  GetAllProductsResponseDto({required this.products});

  factory GetAllProductsResponseDto.fromJson(dynamic json) {
    final jsonList = json is Map<String, dynamic> ? json['rows'] : json;

    if (jsonList is! List) {
      throw const FormatException(
          'La respuesta de categorías no contiene rows');
    }

    return GetAllProductsResponseDto(
      products: jsonList
          .whereType<Map>()
          .map((category) => CategoryDto.fromJson(
                Map<String, dynamic>.from(category),
              ))
          .toList(),
    );
  }
}
