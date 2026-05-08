import 'package:equatable/equatable.dart';
import 'package:pos/features/inventory/domain/entities/variant.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/entities/stock_entry.dart';
import '../../domain/entities/inventory_batch.dart';

abstract class InventoryState extends Equatable {
  const InventoryState();

  @override
  List<Object?> get props => [];
}

class InventoryInitial extends InventoryState {}

class InventoryLoading extends InventoryState {}

class InventoryLoaded extends InventoryState {
  final List<Product> products;
  final List<Category> categories;
  final List<Supplier> suppliers;
  final List<StockEntry> stockEntries;
  
  // Temporary view data
  final List<ProductVariant> selectedProductVariants;
  final List<InventoryBatch> selectedProductBatches;
  final bool isOperationLoading;

  const InventoryLoaded({
    required this.products,
    required this.categories,
    required this.suppliers,
    this.stockEntries = const [],
    this.selectedProductVariants = const [],
    this.selectedProductBatches = const [],
    this.isOperationLoading = false,
  });

  InventoryLoaded copyWith({
    List<Product>? products,
    List<Category>? categories,
    List<Supplier>? suppliers,
    List<StockEntry>? stockEntries,
    List<ProductVariant>? selectedProductVariants,
    List<InventoryBatch>? selectedProductBatches,
    bool? isOperationLoading,
  }) {
    return InventoryLoaded(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      suppliers: suppliers ?? this.suppliers,
      stockEntries: stockEntries ?? this.stockEntries,
      selectedProductVariants: selectedProductVariants ?? this.selectedProductVariants,
      selectedProductBatches: selectedProductBatches ?? this.selectedProductBatches,
      isOperationLoading: isOperationLoading ?? this.isOperationLoading,
    );
  }

  @override
  List<Object?> get props => [
        products,
        categories,
        suppliers,
        stockEntries,
        selectedProductVariants,
        selectedProductBatches,
        isOperationLoading,
      ];
}

class InventoryError extends InventoryState {
  final String message;
  const InventoryError(this.message);

  @override
  List<Object?> get props => [message];
}
