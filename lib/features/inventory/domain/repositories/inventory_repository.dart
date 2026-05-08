import 'package:pos/features/inventory/domain/entities/variant.dart';

import '../entities/category.dart';
import '../entities/supplier.dart';
import '../entities/product.dart';
import '../entities/inventory_batch.dart';
import 'package:pos/features/pos/domain/entities/cart_item.dart';

abstract class InventoryRepository {
  // Categories
  Future<List<Category>> getCategories(String businessId);
  Future<void> addCategory(Category category);

  // Suppliers
  Future<List<Supplier>> getSuppliers(String businessId);
  Future<void> addSupplier(Supplier supplier);

  // Products
  Future<List<Product>> getProducts(String businessId);
  Future<void> addProduct(Product product, {List<ProductVariant>? variants});

  // Variants
  Future<List<ProductVariant>> getVariants(int productId);

  // Stock In (Batch)
  Future<void> stockIn(InventoryBatch batch);

  // Sales
  Future<void> processSale(String businessId, List<CartItem> cartItems);

  // Stock Entries
  Future<List<dynamic>> getStockEntries(String businessId);
  Future<void> adjustStock(int productId, double quantity, String type, String notes, {int? variantId});
  Future<void> adjustBatchStock(int batchId, double quantity, String type, String notes);
  Future<void> stockOut(int productId, double quantity, String notes, {int? variantId});
  // Batches
  Future<List<InventoryBatch>> getBatches(int productId);
}
