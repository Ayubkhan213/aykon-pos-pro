import 'package:equatable/equatable.dart';
import 'cart_item.dart';

class Order extends Equatable {
  final int? id;
  final String businessId;
  final int? customerId;
  final String orderNumber;
  final String orderType; // 'sale' | 'return'
  final int? originalOrderId;
  final double subtotal;
  final double taxAmount;
  final double discountAmount;
  final double transportCharge;
  final double totalAmount;
  final double paidAmount;
  final double outstanding;
  final String status; // 'completed' | 'partial' | 'pending' | 'returned' | 'voided' | 'cancelled'
  final String? notes;
  final DateTime saleDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? customerName;
  final String? customerPhone;
  final List<OrderItem>? items;
  final List<OrderPayment>? payments;

  const Order({
    this.id,
    required this.businessId,
    this.customerId,
    required this.orderNumber,
    this.orderType = 'sale',
    this.originalOrderId,
    required this.subtotal,
    this.taxAmount = 0.0,
    this.discountAmount = 0.0,
    this.transportCharge = 0.0,
    required this.totalAmount,
    this.paidAmount = 0.0,
    required this.outstanding,
    required this.status,
    this.notes,
    required this.saleDate,
    required this.createdAt,
    required this.updatedAt,
    this.customerName,
    this.customerPhone,
    this.items,
    this.payments,
  });

  @override
  List<Object?> get props => [
        id,
        businessId,
        customerId,
        orderNumber,
        orderType,
        originalOrderId,
        subtotal,
        taxAmount,
        discountAmount,
        transportCharge,
        totalAmount,
        paidAmount,
        outstanding,
        status,
        notes,
        saleDate,
        createdAt,
        updatedAt,
        items,
        payments,
      ];
}

class OrderItem extends Equatable {
  final String id;
  final int orderId;
  final int itemId;
  final int? variantId;
  final int? batchId;
  final double quantity;
  final double unitPrice;
  final double costPriceSnapshot;
  final double lineTotal;
  final double lineProfit;
  final String? roomDimensions;
  final double wasteQty;
  final bool isReturned;
  final double returnedQty;

  const OrderItem({
    required this.id,
    required this.orderId,
    required this.itemId,
    this.variantId,
    this.batchId,
    required this.quantity,
    required this.unitPrice,
    required this.costPriceSnapshot,
    required this.lineTotal,
    required this.lineProfit,
    this.roomDimensions,
    this.wasteQty = 0.0,
    this.isReturned = false,
    this.returnedQty = 0.0,
  });

  @override
  List<Object?> get props => [
        id,
        orderId,
        itemId,
        variantId,
        batchId,
        quantity,
        unitPrice,
        costPriceSnapshot,
        lineTotal,
        lineProfit,
        roomDimensions,
        wasteQty,
        isReturned,
        returnedQty,
      ];
}

class OrderPayment extends Equatable {
  final int? id;
  final int orderId;
  final String paymentMethod; // 'cash' | 'card' | 'transfer' | 'credit'
  final String paymentStatus; // 'paid' | 'refunded'
  final double paidAmount;
  final String? transactionRef;
  final DateTime paymentDate;
  final DateTime createdAt;

  const OrderPayment({
    this.id,
    required this.orderId,
    required this.paymentMethod,
    this.paymentStatus = 'paid',
    required this.paidAmount,
    this.transactionRef,
    required this.paymentDate,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        orderId,
        paymentMethod,
        paymentStatus,
        paidAmount,
        transactionRef,
        paymentDate,
        createdAt,
      ];
}
