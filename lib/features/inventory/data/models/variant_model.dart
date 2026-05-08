import '../../domain/entities/variant.dart';
import '../../../../core/constants/db_constants.dart';

class VariantModel extends ProductVariant {
  const VariantModel({
    super.id,
    required super.productId,
    required super.name,
    super.sku,
    super.barcode,
    super.stock,
    super.priceOverride,
    super.imagePath,
    required super.createdAt,
    required super.updatedAt,
  });

  factory VariantModel.fromMap(Map<String, dynamic> map) {
    return VariantModel(
      id: map[DbConstants.id],
      productId: map[DbConstants.productId],
      name: map[DbConstants.variantName],
      sku: map[DbConstants.variantSku],
      barcode: map[DbConstants.variantBarcode],
      stock: (map[DbConstants.variantStock] as num?)?.toDouble() ?? 0.0,
      priceOverride: (map[DbConstants.variantPrice] as num?)?.toDouble(),
      imagePath: map[DbConstants.variantImage],
      createdAt: DateTime.parse(map[DbConstants.createdAt]),
      updatedAt: DateTime.parse(map[DbConstants.updatedAt]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DbConstants.id: id,
      DbConstants.productId: productId,
      DbConstants.variantName: name,
      DbConstants.variantSku: sku,
      DbConstants.variantBarcode: barcode,
      DbConstants.variantStock: stock,
      DbConstants.variantPrice: priceOverride,
      DbConstants.variantImage: imagePath,
      DbConstants.createdAt: createdAt.toIso8601String(),
      DbConstants.updatedAt: updatedAt.toIso8601String(),
    };
  }

  VariantModel copyWith({
    double? stock,
    DateTime? updatedAt,
  }) {
    return VariantModel(
      id: id,
      productId: productId,
      name: name,
      sku: sku,
      barcode: barcode,
      stock: stock ?? this.stock,
      priceOverride: priceOverride,
      imagePath: imagePath,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
