import 'package:equatable/equatable.dart';

class StockEntry extends Equatable {
  final int? id;
  final int productId;
  final String productName; // Joined from products table
  final int? batchId;
  final int? variantId;
  final String stockType; // 'IN' | 'OUT' | 'ADJUSTMENT' | 'RETURN'
  final double quantity;
  final double? costPrice;
  final double? sellingPrice;
  final String? referenceId;
  final String? referenceType;
  final String? performedBy;
  final String? notes;
  final DateTime createdAt;

  const StockEntry({
    this.id,
    required this.productId,
    required this.productName,
    this.batchId,
    this.variantId,
    required this.stockType,
    required this.quantity,
    this.costPrice,
    this.sellingPrice,
    this.referenceId,
    this.referenceType,
    this.performedBy,
    this.notes,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        productId,
        productName,
        batchId,
        variantId,
        stockType,
        quantity,
        costPrice,
        sellingPrice,
        referenceId,
        referenceType,
        performedBy,
        notes,
        createdAt,
      ];
}
