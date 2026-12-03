import 'package:taqueria_vargas/features/products/domain/entities/entities.dart';

class CategoryEntity {
  final String id;
  final String name;
  final String description;
  final String imgUrl;
  final bool active;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<ProductEntity> products;
  bool isSelected = false;

  CategoryEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.imgUrl,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
    required this.products,
    required this.isSelected,
  });

  CategoryEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? imgUrl,
    bool? active,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ProductEntity>? products,
    bool? isSelected,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imgUrl: imgUrl ?? this.imgUrl,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      products: products ?? this.products,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
