import '../../domain/entities/inventory_batch.dart';
import '../../../../core/constants/db_constants.dart';

class InventoryBatchModel extends InventoryBatch {
  const InventoryBatchModel({
    super.id,
    required super.productId,
    super.variantId,
    super.supplierId,
    super.batchNumber,
    required super.initialQty,
    required super.currentQty,
    required super.costPrice,
    super.transportCostTotal,
    super.trueCostPerUnit,
    super.expiryDate,
    required super.createdAt,
    required super.updatedAt,
  });

  factory InventoryBatchModel.fromMap(Map<String, dynamic> map) {
    return InventoryBatchModel(
      id: map[DbConstants.id],
      productId: map[DbConstants.productId],
      variantId: map[DbConstants.variantId],
      supplierId: map[DbConstants.supplierId],
      batchNumber: map[DbConstants.batchNumber],
      initialQty: (map[DbConstants.initialQty] as num).toDouble(),
      currentQty: (map[DbConstants.currentQty] as num).toDouble(),
      costPrice: (map[DbConstants.costPrice] as num).toDouble(),
      transportCostTotal: (map[DbConstants.transportCostTotal] as num?)?.toDouble() ?? 0.0,
      trueCostPerUnit: (map[DbConstants.trueCostPerUnit] as num?)?.toDouble() ?? 0.0,
      expiryDate: map[DbConstants.expiryDate] != null 
          ? DateTime.parse(map[DbConstants.expiryDate]) 
          : null,
      createdAt: DateTime.parse(map[DbConstants.createdAt]),
      updatedAt: DateTime.parse(map[DbConstants.updatedAt]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DbConstants.id: id,
      DbConstants.productId: productId,
      DbConstants.variantId: variantId,
      DbConstants.supplierId: supplierId,
      DbConstants.batchNumber: batchNumber,
      DbConstants.initialQty: initialQty,
      DbConstants.currentQty: currentQty,
      DbConstants.costPrice: costPrice,
      DbConstants.transportCostTotal: transportCostTotal,
      DbConstants.trueCostPerUnit: trueCostPerUnit,
      DbConstants.expiryDate: expiryDate?.toIso8601String(),
      DbConstants.createdAt: createdAt.toIso8601String(),
      DbConstants.updatedAt: updatedAt.toIso8601String(),
    };
  }

  InventoryBatchModel copyWith({
    double? currentQty,
    DateTime? updatedAt,
  }) {
    return InventoryBatchModel(
      id: id,
      productId: productId,
      variantId: variantId,
      supplierId: supplierId,
      batchNumber: batchNumber,
      initialQty: initialQty,
      currentQty: currentQty ?? this.currentQty,
      costPrice: costPrice,
      transportCostTotal: transportCostTotal,
      trueCostPerUnit: trueCostPerUnit,
      expiryDate: expiryDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
