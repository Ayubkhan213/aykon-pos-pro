import '../../../../core/constants/db_constants.dart';
import '../../domain/entities/order.dart';

class OrderModel extends Order {
  const OrderModel({
    super.id,
    required super.businessId,
    super.customerId,
    required super.orderNumber,
    super.orderType,
    super.originalOrderId,
    required super.subtotal,
    super.taxAmount,
    super.discountAmount,
    super.transportCharge,
    required super.totalAmount,
    super.paidAmount,
    required super.outstanding,
    required super.status,
    super.notes,
    required super.saleDate,
    required super.createdAt,
    required super.updatedAt,
    super.customerName,
    super.customerPhone,
    super.items,
    super.payments,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) DbConstants.id: id,
      DbConstants.businessId: businessId,
      DbConstants.customerId: customerId,
      DbConstants.orderNumber: orderNumber,
      DbConstants.orderType: orderType,
      DbConstants.originalOrderId: originalOrderId,
      DbConstants.subtotal: subtotal,
      DbConstants.taxAmount: taxAmount,
      DbConstants.discountAmount: discountAmount,
      DbConstants.transportCharge: transportCharge,
      DbConstants.totalAmount: totalAmount,
      DbConstants.paidAmount: paidAmount,
      DbConstants.outstanding: outstanding,
      DbConstants.orderStatus: status,
      DbConstants.notes: notes,
      DbConstants.saleDate: saleDate.toIso8601String(),
      DbConstants.createdAt: createdAt.toIso8601String(),
      DbConstants.updatedAt: updatedAt.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map[DbConstants.id] as int?,
      businessId: map[DbConstants.businessId] as String,
      customerId: map[DbConstants.customerId] as int?,
      orderNumber: map[DbConstants.orderNumber] as String,
      orderType: map[DbConstants.orderType] as String,
      originalOrderId: map[DbConstants.originalOrderId] as int?,
      subtotal: (map[DbConstants.subtotal] as num).toDouble(),
      taxAmount: (map[DbConstants.taxAmount] as num).toDouble(),
      discountAmount: (map[DbConstants.discountAmount] as num).toDouble(),
      transportCharge: (map[DbConstants.transportCharge] as num).toDouble(),
      totalAmount: (map[DbConstants.totalAmount] as num).toDouble(),
      paidAmount: (map[DbConstants.paidAmount] as num).toDouble(),
      outstanding: (map[DbConstants.outstanding] as num).toDouble(),
      status: map[DbConstants.orderStatus] as String,
      notes: map[DbConstants.notes] as String?,
      saleDate: DateTime.parse(map[DbConstants.saleDate] as String),
      createdAt: DateTime.parse(map[DbConstants.createdAt] as String),
      updatedAt: DateTime.parse(map[DbConstants.updatedAt] as String),
      customerName: map[DbConstants.customerName] as String?,
      customerPhone: map[DbConstants.customerPhone] as String?,
    );
  }
}

class OrderItemModel extends OrderItem {
  const OrderItemModel({
    required super.id,
    required super.orderId,
    required super.itemId,
    super.variantId,
    super.batchId,
    required super.quantity,
    required super.unitPrice,
    required super.costPriceSnapshot,
    required super.lineTotal,
    required super.lineProfit,
    super.roomDimensions,
    super.wasteQty,
    super.isReturned,
    super.returnedQty,
  });

  Map<String, dynamic> toMap() {
    return {
      DbConstants.id: id,
      DbConstants.orderId: orderId,
      DbConstants.itemId: itemId,
      DbConstants.variantId: variantId,
      DbConstants.batchId: batchId,
      DbConstants.quantity: quantity,
      DbConstants.unitPrice: unitPrice,
      DbConstants.costPriceSnapshot: costPriceSnapshot,
      DbConstants.lineTotal: lineTotal,
      DbConstants.lineProfit: lineProfit,
      DbConstants.roomDimensions: roomDimensions,
      DbConstants.wasteQty: wasteQty,
      DbConstants.isReturned: isReturned ? 1 : 0,
      DbConstants.returnedQty: returnedQty,
      DbConstants.createdAt: DateTime.now().toIso8601String(),
      DbConstants.updatedAt: DateTime.now().toIso8601String(),
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map[DbConstants.id] as String,
      orderId: map[DbConstants.orderId] as int,
      itemId: map[DbConstants.itemId] as int,
      variantId: map[DbConstants.variantId] as int?,
      batchId: map[DbConstants.batchId] as int?,
      quantity: (map[DbConstants.quantity] as num).toDouble(),
      unitPrice: (map[DbConstants.unitPrice] as num).toDouble(),
      costPriceSnapshot: (map[DbConstants.costPriceSnapshot] as num).toDouble(),
      lineTotal: (map[DbConstants.lineTotal] as num).toDouble(),
      lineProfit: (map[DbConstants.lineProfit] as num).toDouble(),
      roomDimensions: map[DbConstants.roomDimensions] as String?,
      wasteQty: (map[DbConstants.wasteQty] as num).toDouble(),
      isReturned: (map[DbConstants.isReturned] as int) == 1,
      returnedQty: (map[DbConstants.returnedQty] as num).toDouble(),
    );
  }
}

class OrderPaymentModel extends OrderPayment {
  const OrderPaymentModel({
    super.id,
    required super.orderId,
    required super.paymentMethod,
    super.paymentStatus,
    required super.paidAmount,
    super.transactionRef,
    required super.paymentDate,
    required super.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) DbConstants.id: id,
      DbConstants.orderId: orderId,
      DbConstants.paymentMethod: paymentMethod,
      DbConstants.paymentStatus: paymentStatus,
      DbConstants.paidAmountCol: paidAmount,
      DbConstants.transactionRef: transactionRef,
      DbConstants.paymentDate: paymentDate.toIso8601String(),
      DbConstants.createdAt: createdAt.toIso8601String(),
      DbConstants.updatedAt: DateTime.now().toIso8601String(),
    };
  }

  factory OrderPaymentModel.fromMap(Map<String, dynamic> map) {
    return OrderPaymentModel(
      id: map[DbConstants.id] as int?,
      orderId: map[DbConstants.orderId] as int,
      paymentMethod: map[DbConstants.paymentMethod] as String,
      paymentStatus: map[DbConstants.paymentStatus] as String,
      paidAmount: (map[DbConstants.paidAmountCol] as num).toDouble(),
      transactionRef: map[DbConstants.transactionRef] as String?,
      paymentDate: DateTime.parse(map[DbConstants.paymentDate] as String),
      createdAt: DateTime.parse(map[DbConstants.createdAt] as String),
    );
  }
}
