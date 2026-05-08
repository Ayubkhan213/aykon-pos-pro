import 'package:pos/features/inventory/domain/entities/category.dart';
import 'package:pos/features/inventory/domain/entities/supplier.dart';

import '../../domain/entities/product.dart';
import '../../domain/entities/variant.dart';
import '../../domain/entities/inventory_batch.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_local_datasource.dart';
import '../models/category_model.dart';
import '../models/supplier_model.dart';
import '../models/product_model.dart';
import '../models/variant_model.dart';
import '../models/inventory_batch_model.dart';
import 'package:pos/features/pos/domain/entities/cart_item.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryLocalDataSource localDataSource;

  InventoryRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Category>> getCategories(String businessId) async {
    return await localDataSource.getCategories(businessId);
  }

  @override
  Future<void> addCategory(Category category) async {
    final model = CategoryModel(
      businessId: category.businessId,
      name: category.name,
      description: category.description,
      colorHex: category.colorHex,
      isActive: category.isActive,
      createdAt: category.createdAt,
      updatedAt: category.updatedAt,
    );
    await localDataSource.addCategory(model);
  }

  @override
  Future<List<Supplier>> getSuppliers(String businessId) async {
    return await localDataSource.getSuppliers(businessId);
  }

  @override
  Future<void> addSupplier(Supplier supplier) async {
    final model = SupplierModel(
      businessId: supplier.businessId,
      name: supplier.name,
      phone: supplier.phone,
      email: supplier.email,
      address: supplier.address,
      companyName: supplier.companyName,
      notes: supplier.notes,
      isActive: supplier.isActive,
      createdAt: supplier.createdAt,
      updatedAt: supplier.updatedAt,
    );
    await localDataSource.addSupplier(model);
  }

  @override
  Future<List<Product>> getProducts(String businessId) async {
    return await localDataSource.getProducts(businessId);
  }

  @override
  Future<void> addProduct(
    Product product, {
    List<ProductVariant>? variants,
  }) async {
    final model = ProductModel(
      businessId: product.businessId,
      categoryId: product.categoryId,
      name: product.name,
      barcode: product.barcode,
      sku: product.sku,
      unitType: product.unitType,
      defaultSalePrice: product.defaultSalePrice,
      minSalePrice: product.minSalePrice,
      maxSalePrice: product.maxSalePrice,
      currentStock: product.currentStock,
      lowStockAlert: product.lowStockAlert,
      imagePath: product.imagePath,
      availableForSale: product.availableForSale,
      hasVariants: product.hasVariants,
      description: product.description,
      carpetWidth: product.carpetWidth,
      minProfit: product.minProfit,
      maxProfit: product.maxProfit,
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    );

    final productId = await localDataSource.addProduct(model);

    if (variants != null && variants.isNotEmpty) {
      for (var variant in variants) {
        final variantModel = VariantModel(
          productId: productId,
          name: variant.name,
          sku: variant.sku,
          barcode: variant.barcode,
          stock: variant.stock,
          priceOverride: variant.priceOverride,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await localDataSource.addVariant(variantModel);
      }
    }
  }

  @override
  Future<List<ProductVariant>> getVariants(int productId) async {
    return await localDataSource.getVariantsForProduct(productId);
  }

  @override
  Future<void> stockIn(InventoryBatch batch) async {
    // 1. Get current product
    final product = await localDataSource.getProductById(batch.productId);
    if (product == null) return;

    // 2. Calculate Weighted Average Price (WAC)
    double currentQty = product.currentStock;
    double currentPrice = product.defaultSalePrice;
    double newQty = batch.initialQty;
    double newCost = batch.trueCostPerUnit > 0 ? batch.trueCostPerUnit : batch.costPrice;

    double totalQty = currentQty + newQty;
    double newAvgPrice = totalQty > 0 
        ? ((currentQty * currentPrice) + (newQty * newCost)) / totalQty
        : newCost;

    // 3. Update Variant Stock if applicable
    if (batch.variantId != null) {
      final variants = await localDataSource.getVariantsForProduct(batch.productId);
      final variant = variants.cast<VariantModel?>().firstWhere(
            (v) => v?.id == batch.variantId,
            orElse: () => null,
          );
      if (variant != null) {
        final updatedVariant = VariantModel(
          id: variant.id,
          productId: variant.productId,
          name: variant.name,
          sku: variant.sku,
          barcode: variant.barcode,
          stock: variant.stock + newQty,
          priceOverride: variant.priceOverride,
          imagePath: variant.imagePath,
          createdAt: variant.createdAt,
          updatedAt: DateTime.now(),
        );
        await localDataSource.updateVariant(updatedVariant);
      }
    }

    // 4. Update Main Product Stock and Average Price
    final updatedProduct = ProductModel(
      id: product.id,
      businessId: product.businessId,
      categoryId: product.categoryId,
      name: product.name,
      barcode: product.barcode,
      sku: product.sku,
      unitType: product.unitType,
      defaultSalePrice: newAvgPrice,
      minSalePrice: product.minSalePrice,
      maxSalePrice: product.maxSalePrice,
      currentStock: totalQty,
      lowStockAlert: product.lowStockAlert,
      imagePath: product.imagePath,
      availableForSale: product.availableForSale,
      hasVariants: product.hasVariants,
      description: product.description,
      carpetWidth: product.carpetWidth,
      minProfit: product.minProfit,
      maxProfit: product.maxProfit,
      createdAt: product.createdAt,
      updatedAt: DateTime.now(),
    );

    // 5. Save updates in the database
    final batchModel = InventoryBatchModel(
      productId: batch.productId,
      variantId: batch.variantId,
      supplierId: batch.supplierId,
      batchNumber: batch.batchNumber,
      initialQty: batch.initialQty,
      currentQty: batch.currentQty,
      costPrice: batch.costPrice,
      transportCostTotal: batch.transportCostTotal,
      trueCostPerUnit: batch.trueCostPerUnit,
      createdAt: batch.createdAt,
      updatedAt: batch.updatedAt,
    );

    await localDataSource.stockIn(batchModel);
    await localDataSource.updateProduct(updatedProduct);
  }

  @override
  Future<void> processSale(String businessId, List<CartItem> cartItems) async {
    for (final item in cartItems) {
      await _deductStockFIFO(
        productId: item.product.id!,
        quantity: item.quantity,
        variantId: item.variant?.id,
        notes: 'Sale: ${item.id}',
        referenceType: 'sale',
      );
    }
  }

  @override
  Future<void> stockOut(int productId, double quantity, String notes, {int? variantId}) async {
    await _deductStockFIFO(
      productId: productId,
      quantity: quantity,
      variantId: variantId,
      notes: notes,
      referenceType: 'manual_out',
    );
  }

  Future<void> _deductStockFIFO({
    required int productId,
    required double quantity,
    int? variantId,
    required String notes,
    required String referenceType,
  }) async {
    double remainingToDeduct = quantity;

    // 1. Get available batches (FIFO)
    final List<InventoryBatchModel> batches = await localDataSource.getBatchesForProduct(productId);

    for (final InventoryBatchModel batch in batches) {
      if (remainingToDeduct <= 0) break;
      
      // If batch is variant-specific, only deduct if it matches
      if (variantId != null && batch.variantId != null && batch.variantId != variantId) {
        continue;
      }

      final deductFromThisBatch = remainingToDeduct > batch.currentQty 
          ? batch.currentQty 
          : remainingToDeduct;
      
      final updatedBatch = batch.copyWith(
        currentQty: batch.currentQty - deductFromThisBatch,
        updatedAt: DateTime.now(),
      );

      await localDataSource.updateBatch(updatedBatch);
      remainingToDeduct -= deductFromThisBatch;
      
      // Create Stock Entry for this batch deduction
      // (Optional: depending on how detailed you want logs)
    }

    // 2. Update Product Stock
    final ProductModel? product = await localDataSource.getProductById(productId);
    if (product != null) {
      final updatedProduct = product.copyWith(
        currentStock: product.currentStock - quantity,
        updatedAt: DateTime.now(),
      );
      await localDataSource.updateProduct(updatedProduct);
    }

    // 3. Update Variant Stock if applicable
    if (variantId != null) {
      final List<VariantModel> variants = await localDataSource.getVariantsForProduct(productId);
      final variant = variants.cast<VariantModel?>().firstWhere(
            (v) => v?.id == variantId,
            orElse: () => null,
          );
      if (variant != null) {
        final updatedVariant = variant.copyWith(
          stock: variant.stock - quantity,
          updatedAt: DateTime.now(),
        );
        await localDataSource.updateVariant(updatedVariant);
      }
    }
    
    // 4. Create General Stock Entry
    await localDataSource.adjustStock(productId, -quantity, 'OUT', notes, variantId: variantId);
  }

  @override
  Future<List<dynamic>> getStockEntries(String businessId) async {
    return await localDataSource.getStockEntries(businessId);
  }

  @override
  Future<void> adjustStock(int productId, double quantity, String type, String notes, {int? variantId}) async {
    await localDataSource.adjustStock(productId, quantity, type, notes, variantId: variantId);
  }

  @override
  Future<void> adjustBatchStock(int batchId, double quantity, String type, String notes) async {
    await localDataSource.adjustBatchStock(batchId, quantity, type, notes);
  }

  @override
  Future<List<InventoryBatch>> getBatches(int productId) async {
    return await localDataSource.getBatchesForProduct(productId);
  }
}
