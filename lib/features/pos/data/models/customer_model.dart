import '../../../../core/constants/db_constants.dart';
import '../../domain/entities/customer.dart';

class CustomerModel extends Customer {
  const CustomerModel({
    super.id,
    required super.businessId,
    required super.name,
    super.phone,
    super.address,
    super.notes,
    super.totalSpent,
    super.totalOrders,
    super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) DbConstants.id: id,
      DbConstants.businessId: businessId,
      DbConstants.customerName: name,
      DbConstants.customerPhone: phone,
      DbConstants.customerAddress: address,
      DbConstants.notes: notes,
      DbConstants.totalSpent: totalSpent,
      DbConstants.totalOrders: totalOrders,
      DbConstants.isActive: isActive ? 1 : 0,
      DbConstants.createdAt: createdAt.toIso8601String(),
      DbConstants.updatedAt: updatedAt.toIso8601String(),
    };
  }

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      id: map[DbConstants.id] as int?,
      businessId: map[DbConstants.businessId] as String,
      name: map[DbConstants.customerName] as String,
      phone: map[DbConstants.customerPhone] as String?,
      address: map[DbConstants.customerAddress] as String?,
      notes: map[DbConstants.notes] as String?,
      totalSpent: (map[DbConstants.totalSpent] as num).toDouble(),
      totalOrders: map[DbConstants.totalOrders] as int,
      isActive: (map[DbConstants.isActive] as int) == 1,
      createdAt: DateTime.parse(map[DbConstants.createdAt] as String),
      updatedAt: DateTime.parse(map[DbConstants.updatedAt] as String),
    );
  }
}
