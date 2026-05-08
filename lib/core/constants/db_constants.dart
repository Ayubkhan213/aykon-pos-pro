class DbConstants {
  DbConstants._();

  static const String dbName = 'pos_pro.db';
  static const int dbVersion = 4;

  // ── shared column names ──────────────────────────────────────
  static const String id = 'id';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String isActive = 'is_active';
  static const String notes = 'notes';

  // ── users ────────────────────────────────────────────────────
  static const String usersTable = 'users';
  static const String rowId = 'row_id';
  static const String email = 'email';
  static const String pin = 'pin';
  static const String passwordHash = 'password_hash';
  static const String pinHash = 'pin_hash';
  static const String pinAttempts = 'pin_attempts';
  static const String pinLockedUntil = 'pin_locked_until';
  static const String isBiometricEnabled = 'is_biometric_enabled';
  static const String biometricEnabledAt = 'biometric_enabled_at';
  static const String isEmailVerified = 'is_email_verified';
  static const String isLoggedIn = 'is_logged_in';
  static const String lastLoginAt = 'last_login_at';
  static const String displayName = 'display_name';
  static const String avatarPath = 'avatar_path';
  static const String securityQuestion1 = 'security_question_1';
  static const String securityAnswer1 = 'security_answer_1';
  static const String securityQuestion2 = 'security_question_2';
  static const String securityAnswer2 = 'security_answer_2';
  static const String securityKey = 'security_key';

  // ── sessions ─────────────────────────────────────────────────
  static const String sessionsTable = 'sessions';
  static const String sessionToken = 'session_token';
  static const String userId = 'user_id';
  static const String deviceInfo = 'device_info';
  static const String expiresAt = 'expires_at';
  static const String lastActiveAt = 'last_active_at';

  // ── business_profiles ────────────────────────────────────────
  static const String businessProfilesTable = 'business_profiles';
  static const String businessId = 'business_id';
  static const String name = 'name';
  static const String type = 'type';
  // type values: 'carpet' | 'shoes' | 'books' | 'clothing' | 'pharmacy' | 'general'
  static const String phone = 'phone';
  static const String address = 'address';
  static const String logoPath = 'logo_path';
  static const String currency = 'currency';
  static const String taxNumber = 'tax_number';
  static const String defaultUnitType = 'default_unit_type';
  // default_unit_type: 'sqft' | 'sqm' | 'unit' | 'kg' | 'meter'
  static const String wastePercentage = 'waste_percentage'; // carpet default 5
  static const String hasAreaCalculator = 'has_area_calculator'; // 1 for carpet

  // ── tax_settings ──────────────────────────────────────────────
  static const String taxSettingsTable = 'tax_settings';
  static const String isEnabled = 'is_enabled';
  static const String taxName = 'tax_name';
  static const String taxRate = 'tax_rate';

  // ── receipt_settings ─────────────────────────────────────────
  static const String receiptSettingsTable = 'receipt_settings';
  static const String footerText = 'footer_text';
  static const String showLogo = 'show_logo';
  static const String showAddress = 'show_address';
  static const String showPhone = 'show_phone';
  static const String showTax = 'show_tax';
  static const String showBarcode = 'show_barcode';
  static const String paperSize = 'paper_size'; // '80mm' | '58mm' | 'A4'

  // ── categories ───────────────────────────────────────────────
  static const String categoryTable = 'categories';
  static const String categoryName = 'category_name';
  static const String description = 'description';
  static const String colorHex = 'color_hex';
  static const String unitOverride = 'unit_override';
  // unit_override: nullable — overrides business default for this category

  // ── products ─────────────────────────────────────────────────
  static const String productsTable = 'products';
  static const String productName = 'product_name';
  static const String barcode = 'barcode';
  static const String sku = 'sku';
  static const String categoryId = 'category_id';
  static const String unitType = 'unit_type';
  // unit_type: 'sqft' | 'sqm' | 'unit' | 'kg' | 'meter'
  static const String defaultSalePrice = 'default_sale_price';
  static const String minSalePrice = 'min_sale_price';
  static const String maxSalePrice = 'max_sale_price';
  static const String currentStock = 'current_stock'; // running total (REAL)
  static const String lowStockAlert = 'low_stock_alert';
  static const String imagePath = 'image_path';
  static const String availableForSale = 'available_for_sale';
  static const String hasVariants = 'has_variants'; // 1 for shoes (sizes)
  static const String carpetWidth = 'carpet_width'; // Fixed width for rolls
  static const String minProfit = 'min_profit';
  static const String maxProfit = 'max_profit';

  // ── product_variants (shoe sizes, book editions, etc.) ───────
  static const String productVariantsTable = 'product_variants';
  static const String productId = 'product_id';
  static const String variantName = 'variant_name'; // e.g. "Size 42", "Red"
  static const String variantSku = 'variant_sku';
  static const String variantBarcode = 'variant_barcode';
  static const String variantStock = 'variant_stock';
  static const String variantPrice = 'variant_price'; // nullable price override
  static const String variantImage = 'variant_image';

  // ── suppliers ────────────────────────────────────────────────
  static const String suppliersTable = 'suppliers';
  static const String supplierName = 'supplier_name';
  static const String supplierPhone = 'supplier_phone';
  static const String supplierEmail = 'supplier_email';
  static const String supplierAddress = 'supplier_address';
  static const String supplierCompanyName = 'supplier_company_name';
  static const String supplierId = 'supplier_id';

  // ── inventory_batches ────────────────────────────────────────
  static const String inventoryBatchTable = 'inventory_batches';
  static const String variantId = 'variant_id';
  static const String batchId = 'batch_id';
  static const String initialQty = 'initial_qty';
  static const String currentQty = 'current_qty';
  static const String expiryDate = 'expiry_date';
  static const String costPrice = 'cost_price'; // buy price per unit
  static const String transportCostTotal = 'transport_cost_total';
  static const String transportCostPerUnit = 'transport_cost_per_unit';
  static const String trueCostPerUnit =
      'true_cost_per_unit'; // cost + transport
  static const String batchMinSalePrice = 'batch_min_sale_price';
  static const String batchMaxSalePrice = 'batch_max_sale_price';
  static const String batchNumber = 'batch_number';

  // ── stock_entries ────────────────────────────────────────────
  static const String stockEntriesTable = 'stock_entries';
  static const String stockType = 'stock_type';
  // stock_type: 'IN' | 'OUT' | 'ADJUSTMENT' | 'RETURN'
  static const String stockQuantity = 'stock_qty';
  static const String stockCostPrice = 'stock_cost_price';
  static const String stockSellingPrice = 'stock_selling_price';
  static const String stockReferenceId = 'reference_id';
  static const String stockReferenceType = 'reference_type';
  // reference_type: 'order' | 'order_return' | 'manual' | 'adjustment'
  static const String performedBy = 'performed_by';

  // ── inventory_transactions (audit log) ───────────────────────
  static const String inventoryTransactionTable = 'inventory_transactions';
  static const String txnType = 'txn_type';
  static const String qtyChange = 'qty_change';
  static const String referenceId = 'reference_id';
  static const String referenceType = 'reference_type';

  // ── customers ────────────────────────────────────────────────
  static const String customersTable = 'customers';
  static const String customerName = 'customer_name';
  static const String customerPhone = 'customer_phone';
  static const String customerAddress = 'customer_address';
  static const String totalSpent = 'total_spent';
  static const String totalOrders = 'total_orders';

  // ── orders ───────────────────────────────────────────────────
  static const String ordersTable = 'orders';
  static const String orderNumber = 'order_number';
  static const String customerId = 'customer_id';
  static const String subtotal = 'subtotal';
  static const String taxAmount = 'tax_amount';
  static const String discountAmount = 'discount_amount';
  static const String transportCharge = 'transport_charge';
  static const String totalAmount = 'total_amount';
  static const String paidAmount = 'paid_amount';
  static const String outstanding = 'outstanding';
  static const String orderStatus = 'order_status';
  static const String orderStatusCompleted = 'completed';
  static const String orderStatusPartial = 'partial';
  static const String orderStatusPending = 'pending';
  static const String orderStatusReturned = 'returned';
  static const String orderStatusVoided = 'voided';
  static const String orderStatusCancelled = 'cancelled';
  // order_status: 'completed' | 'partial' | 'pending' | 'returned' | 'voided' | 'cancelled'
  static const String orderType = 'order_type';
  // order_type: 'sale' | 'return'
  static const String originalOrderId = 'original_order_id'; // for returns
  static const String saleDate = 'sale_date';

  // ── order_items ──────────────────────────────────────────────
  static const String orderItemsTable = 'order_items';
  static const String orderId = 'order_id';
  static const String itemId = 'item_id'; // alias for product_id
  static const String quantity = 'quantity'; // REAL for sqft
  static const String unitPrice = 'unit_price';
  static const String costPriceSnapshot = 'cost_price_snapshot';
  static const String lineTotal = 'line_total';
  static const String lineProfit = 'line_profit';
  static const String roomDimensions = 'room_dimensions'; // JSON for carpet
  static const String wasteQty = 'waste_qty';
  static const String isReturned = 'is_returned';
  static const String returnedQty = 'returned_qty';

  // ── order_payments ───────────────────────────────────────────
  static const String orderPaymentsTable = 'order_payments';
  static const String paymentMethod = 'payment_method';
  // payment_method: 'cash' | 'card' | 'transfer' | 'credit'
  static const String paymentStatus = 'payment_status';
  static const String paidAmountCol = 'paid_amount';
  static const String transactionRef = 'transaction_ref';
  static const String paymentDate = 'payment_date';

  // ── order_returns ────────────────────────────────────────────
  static const String orderReturnsTable = 'order_returns';
  static const String returnOrderId = 'return_order_id';
  static const String returnReason = 'return_reason';
  static const String refundAmount = 'refund_amount';
  static const String refundMethod = 'refund_method';
  static const String restockItems = 'restock_items'; // 1 = put back to stock
  static const String returnDate = 'return_date';
  static const String returnedBy = 'returned_by';

  // ── order_return_items ───────────────────────────────────────
  static const String orderReturnItemsTable = 'order_return_items';
  static const String returnId = 'return_id';
  static const String orderItemId = 'order_item_id';
  static const String returnQty = 'return_qty';
  static const String returnUnitPrice = 'return_unit_price';
  static const String returnLineTotal = 'return_line_total';


  // ── analytics_cache ──────────────────────────────────────────
  static const String analyticsCacheTable = 'analytics_cache';
  static const String periodType = 'period_type'; // 'day'|'week'|'month'
  static const String periodKey = 'period_key'; // '2025-04-27' | '2025-04'
  static const String totalRevenue = 'total_revenue';
  static const String totalCost = 'total_cost';
  static const String totalProfit = 'total_profit';
  static const String totalSqftSold = 'total_sqft_sold';
  static const String transportRevenue = 'transport_revenue';
  static const String totalReturns = 'total_returns';
  static const String refundTotal = 'refund_total';

  // ── printers ─────────────────────────────────────────────────
  static const String printersTable = 'printers';
  static const String printerType = 'printer_type';
  static const String printerUrl = 'url';
  static const String printerLocation = 'location';
  static const String printerModel = 'model';
  static const String isDefault = 'is_default';
  static const String isAvailable = 'is_available';
}
