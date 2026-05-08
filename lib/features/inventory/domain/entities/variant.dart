import 'package:equatable/equatable.dart';

class ProductVariant extends Equatable {
  final int? id;
  final int productId;
  final String name; // e.g., "Red", "Blue", "Size 42"
  final String? sku;
  final String? barcode;
  final double stock;
  final double? priceOverride;
  final String? imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProductVariant({
    this.id,
    required this.productId,
    required this.name,
    this.sku,
    this.barcode,
    this.stock = 0.0,
    this.priceOverride,
    this.imagePath,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, productId, name, stock, priceOverride, imagePath];
}
