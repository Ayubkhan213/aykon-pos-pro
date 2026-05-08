import 'package:equatable/equatable.dart';

class BusinessProfile extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String type;
  final String? phone;
  final String? address;
  final String? logoPath;
  final String currency;
  final String? taxNumber;
  final String defaultUnitType;
  final double wastePercentage;
  final bool hasAreaCalculator;

  const BusinessProfile({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    this.phone,
    this.address,
    this.logoPath,
    this.currency = 'PKR',
    this.taxNumber,
    this.defaultUnitType = 'unit',
    this.wastePercentage = 5.0,
    this.hasAreaCalculator = false,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        type,
        phone,
        address,
        logoPath,
        currency,
        taxNumber,
        defaultUnitType,
        wastePercentage,
        hasAreaCalculator,
      ];
}
