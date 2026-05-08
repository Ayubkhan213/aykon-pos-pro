import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  final int? id;
  final String businessId;
  final String name;
  final String? phone;
  final String? address;
  final String? notes;
  final double totalSpent;
  final int totalOrders;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Customer({
    this.id,
    required this.businessId,
    required this.name,
    this.phone,
    this.address,
    this.notes,
    this.totalSpent = 0.0,
    this.totalOrders = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        businessId,
        name,
        phone,
        address,
        notes,
        totalSpent,
        totalOrders,
        isActive,
        createdAt,
        updatedAt,
      ];
}
