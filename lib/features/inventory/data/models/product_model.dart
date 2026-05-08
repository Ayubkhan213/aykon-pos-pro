import '../../domain/entities/product.dart';
import '../../../../core/constants/db_constants.dart';

class ProductModel extends Product {
  const ProductModel({
    super.id,
    required super.businessId,
    super.categoryId,
    required super.name,
    super.barcode,
    super.sku,
    super.unitType,
    super.defaultSalePrice,
    super.minSalePrice,
    super.maxSalePrice,
    super.currentStock,
    super.lowStockAlert,
    super.imagePath,
    super.availableForSale,
    super.hasVariants,
    super.description,
    super.carpetWidth,
    super.minProfit,
    super.maxProfit,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map[DbConstants.id],
      businessId: map[DbConstants.businessId],
      categoryId: map[DbConstants.categoryId],
      name: map[DbConstants.productName],
      barcode: map[DbConstants.barcode],
      sku: map[DbConstants.sku],
      unitType: map[DbConstants.unitType] ?? 'unit',
      defaultSalePrice:
          (map[DbConstants.defaultSalePrice] as num?)?.toDouble() ?? 0.0,
      minSalePrice: (map[DbConstants.minSalePrice] as num?)?.toDouble() ?? 0.0,
      maxSalePrice: (map[DbConstants.maxSalePrice] as num?)?.toDouble() ?? 0.0,
      currentStock: (map[DbConstants.currentStock] as num?)?.toDouble() ?? 0.0,
      lowStockAlert:
          (map[DbConstants.lowStockAlert] as num?)?.toDouble() ?? 5.0,
      imagePath: map[DbConstants.imagePath],
      availableForSale: map[DbConstants.availableForSale] == 1,
      hasVariants: map[DbConstants.hasVariants] == 1,
      description: map[DbConstants.description],
      carpetWidth: (map[DbConstants.carpetWidth] as num?)?.toDouble(),
      minProfit: (map[DbConstants.minProfit] as num?)?.toDouble() ?? 0.0,
      maxProfit: (map[DbConstants.maxProfit] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(map[DbConstants.createdAt]),
      updatedAt: DateTime.parse(map[DbConstants.updatedAt]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DbConstants.id: id,
      DbConstants.businessId: businessId,
      DbConstants.categoryId: categoryId,
      DbConstants.productName: name,
      DbConstants.barcode: barcode,
      DbConstants.sku: sku,
      DbConstants.unitType: unitType,
      DbConstants.defaultSalePrice: defaultSalePrice,
      DbConstants.minSalePrice: minSalePrice,
      DbConstants.maxSalePrice: maxSalePrice,
      DbConstants.currentStock: currentStock,
      DbConstants.lowStockAlert: lowStockAlert,
      DbConstants.imagePath: imagePath,
      DbConstants.availableForSale: availableForSale ? 1 : 0,
      DbConstants.hasVariants: hasVariants ? 1 : 0,
      DbConstants.description: description,
      DbConstants.carpetWidth: carpetWidth,
      DbConstants.minProfit: minProfit,
      DbConstants.maxProfit: maxProfit,
      DbConstants.createdAt: createdAt.toIso8601String(),
      DbConstants.updatedAt: updatedAt.toIso8601String(),
    };
  }

  ProductModel copyWith({
    double? currentStock,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id,
      businessId: businessId,
      categoryId: categoryId,
      name: name,
      barcode: barcode,
      sku: sku,
      unitType: unitType,
      defaultSalePrice: defaultSalePrice,
      minSalePrice: minSalePrice,
      maxSalePrice: maxSalePrice,
      currentStock: currentStock ?? this.currentStock,
      lowStockAlert: lowStockAlert,
      imagePath: imagePath,
      availableForSale: availableForSale,
      hasVariants: hasVariants,
      description: description,
      carpetWidth: carpetWidth,
      minProfit: minProfit,
      maxProfit: maxProfit,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
