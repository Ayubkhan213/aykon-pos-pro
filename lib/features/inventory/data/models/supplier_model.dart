import '../../domain/entities/supplier.dart';
import '../../../../core/constants/db_constants.dart';

class SupplierModel extends Supplier {
  const SupplierModel({
    super.id,
    required super.businessId,
    required super.name,
    super.phone,
    super.email,
    super.address,
    super.companyName,
    super.notes,
    super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  factory SupplierModel.fromMap(Map<String, dynamic> map) {
    return SupplierModel(
      id: map[DbConstants.id],
      businessId: map[DbConstants.businessId],
      name: map[DbConstants.supplierName],
      phone: map[DbConstants.supplierPhone],
      email: map[DbConstants.supplierEmail],
      address: map[DbConstants.supplierAddress],
      companyName: map[DbConstants.supplierCompanyName],
      notes: map[DbConstants.notes],
      isActive: map[DbConstants.isActive] == 1,
      createdAt: DateTime.parse(map[DbConstants.createdAt]),
      updatedAt: DateTime.parse(map[DbConstants.updatedAt]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DbConstants.id: id,
      DbConstants.businessId: businessId,
      DbConstants.supplierName: name,
      DbConstants.supplierPhone: phone,
      DbConstants.supplierEmail: email,
      DbConstants.supplierAddress: address,
      DbConstants.supplierCompanyName: companyName,
      DbConstants.notes: notes,
      DbConstants.isActive: isActive ? 1 : 0,
      DbConstants.createdAt: createdAt.toIso8601String(),
      DbConstants.updatedAt: updatedAt.toIso8601String(),
    };
  }
}
