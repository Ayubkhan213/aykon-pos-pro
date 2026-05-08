import '../../../../core/constants/db_constants.dart';
import '../../domain/entities/business_profile.dart';

class BusinessProfileModel extends BusinessProfile {
  const BusinessProfileModel({
    required super.id,
    required super.userId,
    required super.name,
    required super.type,
    super.phone,
    super.address,
    super.logoPath,
    super.currency,
    super.taxNumber,
    super.defaultUnitType,
    super.wastePercentage,
    super.hasAreaCalculator,
  });

  factory BusinessProfileModel.fromJson(Map<String, dynamic> json) {
    return BusinessProfileModel(
      id: json[DbConstants.id] as String,
      userId: json[DbConstants.userId] as String,
      name: json[DbConstants.name] as String,
      type: json[DbConstants.type] as String,
      phone: json[DbConstants.phone] as String?,
      address: json[DbConstants.address] as String?,
      logoPath: json[DbConstants.logoPath] as String?,
      currency: json[DbConstants.currency] as String? ?? 'PKR',
      taxNumber: json[DbConstants.taxNumber] as String?,
      defaultUnitType: json[DbConstants.defaultUnitType] as String? ?? 'unit',
      wastePercentage: (json[DbConstants.wastePercentage] as num? ?? 5.0).toDouble(),
      hasAreaCalculator: (json[DbConstants.hasAreaCalculator] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      DbConstants.id: id,
      DbConstants.userId: userId,
      DbConstants.name: name,
      DbConstants.type: type,
      DbConstants.phone: phone,
      DbConstants.address: address,
      DbConstants.logoPath: logoPath,
      DbConstants.currency: currency,
      DbConstants.taxNumber: taxNumber,
      DbConstants.defaultUnitType: defaultUnitType,
      DbConstants.wastePercentage: wastePercentage,
      DbConstants.hasAreaCalculator: hasAreaCalculator ? 1 : 0,
      DbConstants.isActive: 1,
      DbConstants.createdAt: DateTime.now().toIso8601String(),
      DbConstants.updatedAt: DateTime.now().toIso8601String(),
    };
  }

  factory BusinessProfileModel.fromEntity(BusinessProfile entity) {
    return BusinessProfileModel(
      id: entity.id,
      userId: entity.userId,
      name: entity.name,
      type: entity.type,
      phone: entity.phone,
      address: entity.address,
      logoPath: entity.logoPath,
      currency: entity.currency,
      taxNumber: entity.taxNumber,
      defaultUnitType: entity.defaultUnitType,
      wastePercentage: entity.wastePercentage,
      hasAreaCalculator: entity.hasAreaCalculator,
    );
  }
}
