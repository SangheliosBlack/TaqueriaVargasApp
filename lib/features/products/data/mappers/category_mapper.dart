import 'package:taqueria_vargas/features/products/domain/entities/entities.dart';
import 'package:taqueria_vargas/features/products/data/mappers/mappers.dart';
import 'package:taqueria_vargas/features/products/data/dtos/dtos.dart';

class CategoryMapper {
  static CategoryEntity fromDto(CategoryDto dto) {
    return CategoryEntity(
      id: dto.id,
      name: dto.name,
      description: dto.description,
      imgUrl: dto.imgUrl,
      active: dto.active,
      createdAt: dto.createdAt,
      updatedAt: dto.updatedAt,
      products: dto.products.map(ProductMapper.fromDto).toList(),
      isSelected: dto.id == 'all',
    );
  }

  static List<CategoryEntity> fromDtoList(
      {required List<CategoryDto> dtoList}) {
    dtoList.insert(
        0,
        CategoryDto(
          id: 'all',
          name: 'Todas',
          description: 'Todas las categorías',
          imgUrl: '',
          active: true,
          createdAt: null,
          updatedAt: null,
          products: const [],
        ));

    return dtoList.map(fromDto).toList();
  }
}
