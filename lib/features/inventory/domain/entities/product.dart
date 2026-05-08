import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int? id;
  final String businessId;
  final int? categoryId;
  final String name;
  final String? barcode;
  final String? sku;
  final String unitType; // 'sqft', 'unit', etc.
  final double defaultSalePrice;
  final double minSalePrice;
  final double maxSalePrice;
  final double currentStock;
  final double lowStockAlert;
  final String? imagePath;
  final bool availableForSale;
  final bool hasVariants;
  final String? description;
  final double? carpetWidth; // Fixed width of the carpet roll (e.g., 12ft)
  final double minProfit;
  final double maxProfit;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    this.id,
    required this.businessId,
    this.categoryId,
    required this.name,
    this.barcode,
    this.sku,
    this.unitType = 'unit',
    this.defaultSalePrice = 0.0,
    this.minSalePrice = 0.0,
    this.maxSalePrice = 0.0,
    this.currentStock = 0.0,
    this.lowStockAlert = 5.0,
    this.imagePath,
    this.availableForSale = true,
    this.hasVariants = false,
    this.description,
    this.carpetWidth,
    this.minProfit = 0.0,
    this.maxProfit = 0.0,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        businessId,
        categoryId,
        name,
        barcode,
        sku,
        unitType,
        currentStock,
        defaultSalePrice,
        minSalePrice,
        maxSalePrice,
        hasVariants,
        carpetWidth,
        minProfit,
        maxProfit,
      ];
}
