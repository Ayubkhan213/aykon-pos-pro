import 'package:equatable/equatable.dart';

class Supplier extends Equatable {
  final int? id;
  final String businessId;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? companyName;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Supplier({
    this.id,
    required this.businessId,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.companyName,
    this.notes,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, businessId, name, phone, email, address, companyName, isActive];
}
