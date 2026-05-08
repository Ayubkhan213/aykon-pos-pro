import 'package:equatable/equatable.dart';
import 'package:pos/features/inventory/domain/entities/variant.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/entities/inventory_batch.dart';

abstract class InventoryEvent extends Equatable {
  const InventoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadInventory extends InventoryEvent {
  final String businessId;
  const LoadInventory(this.businessId);
}

class AddCategoryEvent extends InventoryEvent {
  final Category category;
  const AddCategoryEvent(this.category);
}

class AddSupplierEvent extends InventoryEvent {
  final Supplier supplier;
  const AddSupplierEvent(this.supplier);
}

class AddProductEvent extends InventoryEvent {
  final Product product;
  final List<ProductVariant>? variants;
  const AddProductEvent(this.product, {this.variants});
}

class StockInEvent extends InventoryEvent {
  final InventoryBatch batch;
  final String businessId;
  const StockInEvent(this.batch, this.businessId);

  @override
  List<Object?> get props => [batch, businessId];
}

class LoadProductVariants extends InventoryEvent {
  final int productId;
  const LoadProductVariants(this.productId);
}

class LoadStockEntries extends InventoryEvent {
  final String businessId;
  const LoadStockEntries(this.businessId);
}

class LoadProductBatches extends InventoryEvent {
  final int productId;
  const LoadProductBatches(this.productId);
}

class AdjustStockEvent extends InventoryEvent {
  final int productId;
  final double quantity;
  final String type; // 'ADJUSTMENT' | 'OUT'
  final String notes;
  final int? variantId;
  final String businessId;
  const AdjustStockEvent({
    required this.productId,
    required this.quantity,
    required this.type,
    required this.notes,
    this.variantId,
    required this.businessId,
  });
}

class AdjustBatchStockEvent extends InventoryEvent {
  final int batchId;
  final int productId;
  final double quantity;
  final String type; // 'IN' | 'OUT'
  final String notes;
  final String businessId;

  const AdjustBatchStockEvent({
    required this.batchId,
    required this.productId,
    required this.quantity,
    required this.type,
    required this.notes,
    required this.businessId,
  });

  @override
  List<Object?> get props => [batchId, productId, quantity, type, notes, businessId];
}

class ManualStockOutEvent extends InventoryEvent {
  final int productId;
  final double quantity;
  final String notes;
  final int? variantId;
  final String businessId;

  const ManualStockOutEvent({
    required this.productId,
    required this.quantity,
    required this.notes,
    this.variantId,
    required this.businessId,
  });

  @override
  List<Object?> get props => [productId, quantity, notes, variantId, businessId];
}
