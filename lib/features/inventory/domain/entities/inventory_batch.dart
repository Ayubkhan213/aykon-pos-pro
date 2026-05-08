import 'package:equatable/equatable.dart';

class InventoryBatch extends Equatable {
  final int? id;
  final int productId;
  final int? variantId;
  final int? supplierId;
  final String? batchNumber;
  final double initialQty;
  final double currentQty;
  final double costPrice;
  final double transportCostTotal;
  final double trueCostPerUnit;
  final DateTime? expiryDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InventoryBatch({
    this.id,
    required this.productId,
    this.variantId,
    this.supplierId,
    this.batchNumber,
    required this.initialQty,
    required this.currentQty,
    required this.costPrice,
    this.transportCostTotal = 0.0,
    this.trueCostPerUnit = 0.0,
    this.expiryDate,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        productId,
        variantId,
        batchNumber,
        initialQty,
        currentQty,
        costPrice,
        expiryDate,
        createdAt,
        updatedAt,
      ];
}
