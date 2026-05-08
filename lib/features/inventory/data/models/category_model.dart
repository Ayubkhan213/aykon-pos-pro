import '../../domain/entities/category.dart';
import '../../../../core/constants/db_constants.dart';

class CategoryModel extends Category {
  const CategoryModel({
    super.id,
    required super.businessId,
    required super.name,
    super.description,
    super.colorHex,
    super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map[DbConstants.id],
      businessId: map[DbConstants.businessId],
      name: map[DbConstants.categoryName],
      description: map[DbConstants.description],
      colorHex: map[DbConstants.colorHex] ?? '#534AB7',
      isActive: map[DbConstants.isActive] == 1,
      createdAt: DateTime.parse(map[DbConstants.createdAt]),
      updatedAt: DateTime.parse(map[DbConstants.updatedAt]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DbConstants.id: id,
      DbConstants.businessId: businessId,
      DbConstants.categoryName: name,
      DbConstants.description: description,
      DbConstants.colorHex: colorHex,
      DbConstants.isActive: isActive ? 1 : 0,
      DbConstants.createdAt: createdAt.toIso8601String(),
      DbConstants.updatedAt: updatedAt.toIso8601String(),
    };
  }
}
