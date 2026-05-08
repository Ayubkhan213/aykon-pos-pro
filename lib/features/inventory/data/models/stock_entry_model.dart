import '../../../../core/constants/db_constants.dart';
import '../../domain/entities/stock_entry.dart';

class StockEntryModel extends StockEntry {
  const StockEntryModel({
    super.id,
    required super.productId,
    required super.productName,
    super.batchId,
    super.variantId,
    required super.stockType,
    required super.quantity,
    super.costPrice,
    super.sellingPrice,
    super.referenceId,
    super.referenceType,
    super.performedBy,
    super.notes,
    required super.createdAt,
  });

  factory StockEntryModel.fromMap(Map<String, dynamic> map) {
    return StockEntryModel(
      id: map[DbConstants.id] as int?,
      productId: map[DbConstants.productId] as int,
      productName: map[DbConstants.productName] as String? ?? 'Unknown Product',
      batchId: map[DbConstants.batchId] as int?,
      variantId: map[DbConstants.variantId] as int?,
      stockType: map[DbConstants.stockType] as String,
      quantity: (map[DbConstants.stockQuantity] as num).toDouble(),
      costPrice: (map[DbConstants.stockCostPrice] as num?)?.toDouble(),
      sellingPrice: (map[DbConstants.stockSellingPrice] as num?)?.toDouble(),
      referenceId: map[DbConstants.stockReferenceId] as String?,
      referenceType: map[DbConstants.stockReferenceType] as String?,
      performedBy: map[DbConstants.performedBy] as String?,
      notes: map[DbConstants.notes] as String?,
      createdAt: DateTime.parse(map[DbConstants.createdAt] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) DbConstants.id: id,
      DbConstants.productId: productId,
      DbConstants.batchId: batchId,
      DbConstants.variantId: variantId,
      DbConstants.stockType: stockType,
      DbConstants.stockQuantity: quantity,
      DbConstants.stockCostPrice: costPrice,
      DbConstants.stockSellingPrice: sellingPrice,
      DbConstants.stockReferenceId: referenceId,
      DbConstants.stockReferenceType: referenceType,
      DbConstants.performedBy: performedBy,
      DbConstants.notes: notes,
      DbConstants.createdAt: createdAt.toIso8601String(),
    };
  }
}
