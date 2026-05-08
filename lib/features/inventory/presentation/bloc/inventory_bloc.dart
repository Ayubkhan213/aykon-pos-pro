import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/inventory_repository.dart';
import 'inventory_event.dart';
import 'inventory_state.dart';
import '../../domain/entities/stock_entry.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final InventoryRepository repository;

  InventoryBloc({required this.repository}) : super(InventoryInitial()) {
    on<LoadInventory>(_onLoadInventory);
    on<AddCategoryEvent>(_onAddCategory);
    on<AddSupplierEvent>(_onAddSupplier);
    on<AddProductEvent>(_onAddProduct);
    on<StockInEvent>(_onStockIn);
    on<LoadProductVariants>(_onLoadVariants);
    on<LoadStockEntries>(_onLoadStockEntries);
    on<LoadProductBatches>(_onLoadBatches);
    on<AdjustStockEvent>(_onAdjustStock);
    on<AdjustBatchStockEvent>(_onAdjustBatchStock);
    on<ManualStockOutEvent>(_onManualStockOut);
  }

  Future<void> _onManualStockOut(ManualStockOutEvent event, Emitter<InventoryState> emit) async {
    try {
      await repository.stockOut(
        event.productId,
        event.quantity,
        event.notes,
        variantId: event.variantId,
      );
      add(LoadInventory(event.businessId));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  Future<void> _onAdjustBatchStock(AdjustBatchStockEvent event, Emitter<InventoryState> emit) async {
    try {
      await repository.adjustBatchStock(
        event.batchId,
        event.quantity,
        event.type,
        event.notes,
      );
      // Reload batches for the product and the general inventory
      final batches = await repository.getBatches(event.productId);
      if (state is InventoryLoaded) {
        emit((state as InventoryLoaded).copyWith(selectedProductBatches: batches));
      }
      add(LoadInventory(event.businessId));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  Future<void> _onLoadInventory(LoadInventory event, Emitter<InventoryState> emit) async {
    emit(InventoryLoading());
    try {
      final products = await repository.getProducts(event.businessId);
      final categories = await repository.getCategories(event.businessId);
      final suppliers = await repository.getSuppliers(event.businessId);
      final stockEntries = await repository.getStockEntries(event.businessId);
      
      emit(InventoryLoaded(
        products: products, 
        categories: categories, 
        suppliers: suppliers,
        stockEntries: stockEntries.cast<StockEntry>(),
      ));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  Future<void> _onAddCategory(AddCategoryEvent event, Emitter<InventoryState> emit) async {
    try {
      await repository.addCategory(event.category);
      add(LoadInventory(event.category.businessId));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  Future<void> _onAddSupplier(AddSupplierEvent event, Emitter<InventoryState> emit) async {
    try {
      await repository.addSupplier(event.supplier);
      add(LoadInventory(event.supplier.businessId));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  Future<void> _onAddProduct(AddProductEvent event, Emitter<InventoryState> emit) async {
    try {
      await repository.addProduct(event.product, variants: event.variants);
      add(LoadInventory(event.product.businessId));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  Future<void> _onStockIn(StockInEvent event, Emitter<InventoryState> emit) async {
    try {
      await repository.stockIn(event.batch);
      add(LoadInventory(event.businessId));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  Future<void> _onLoadVariants(LoadProductVariants event, Emitter<InventoryState> emit) async {
    if (state is InventoryLoaded) {
      try {
        final variants = await repository.getVariants(event.productId);
        emit((state as InventoryLoaded).copyWith(selectedProductVariants: variants));
      } catch (e) {
        // Keep current state but notify of error if needed
      }
    }
  }

  Future<void> _onLoadStockEntries(LoadStockEntries event, Emitter<InventoryState> emit) async {
    if (state is InventoryLoaded) {
      try {
        final entries = await repository.getStockEntries(event.businessId);
        emit((state as InventoryLoaded).copyWith(stockEntries: entries.cast<StockEntry>()));
      } catch (e) {
        // Keep current state
      }
    }
  }

  Future<void> _onLoadBatches(LoadProductBatches event, Emitter<InventoryState> emit) async {
    if (state is InventoryLoaded) {
      try {
        final batches = await repository.getBatches(event.productId);
        emit((state as InventoryLoaded).copyWith(selectedProductBatches: batches));
      } catch (e) {
        // Keep current state
      }
    }
  }

  Future<void> _onAdjustStock(AdjustStockEvent event, Emitter<InventoryState> emit) async {
    try {
      await repository.adjustStock(
        event.productId, 
        event.quantity, 
        event.type, 
        event.notes, 
        variantId: event.variantId
      );
      add(LoadInventory(event.businessId));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }
}
