import 'package:taqueria_vargas/features/products/data/dtos/dtos.dart';

class CategoryDto {
  final String id;
  final String name;
  final String description;
  final String imgUrl;
  final bool active;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<ProductDto> products;

  CategoryDto({
    required this.id,
    required this.name,
    required this.description,
    required this.imgUrl,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
    required this.products,
  });

  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    final productsJson = json['products'];

    return CategoryDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imgUrl: (json['imageUrl'] ?? json['img_url'])?.toString() ?? '',
      active: json['active'] as bool? ?? true,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
      products: productsJson is List
          ? productsJson
              .whereType<Map>()
              .map((product) => ProductDto.fromJson(
                    Map<String, dynamic>.from(product),
                  ))
              .toList()
          : const [],
    );
  }
}
