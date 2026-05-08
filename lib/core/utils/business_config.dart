enum BusinessType {
  carpet,    // area calculator, sqft, transport, price tiers
  shoes,     // product variants (sizes), barcode scan
  books,     // barcode=ISBN, unit qty, no area calc
  clothing,  // variants (size+colour)
  pharmacy,  // expiry dates mandatory, FIFO batch, drug names
  general,   // simple unit qty, no special mode
}

class BusinessConfig {
  final BusinessType type;
  final String currency;
  final String defaultUnitType;  // 'sqft' | 'unit' | 'kg' | 'meter'
  final double wastePercentage;
  final bool hasAreaCalculator;
  final bool hasVariants;
  final bool hasExpiryDates;
  final bool hasBarcode;
  final bool hasPriceTiers;
  final bool hasTransportCost;

  const BusinessConfig._({
    required this.type,
    required this.currency,
    required this.defaultUnitType,
    required this.wastePercentage,
    required this.hasAreaCalculator,
    required this.hasVariants,
    required this.hasExpiryDates,
    required this.hasBarcode,
    required this.hasPriceTiers,
    required this.hasTransportCost,
  });

  factory BusinessConfig.fromType(
    String typeStr, {
    String currency = 'PKR',
    double wastePercentage = 5.0,
  }) {
    final type = BusinessType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => BusinessType.general,
    );

    return switch (type) {
      BusinessType.carpet => BusinessConfig._(
          type: type,
          currency: currency,
          defaultUnitType: 'sqft',
          wastePercentage: wastePercentage,
          hasAreaCalculator: true,
          hasVariants: false,
          hasExpiryDates: false,
          hasBarcode: true,
          hasPriceTiers: true,
          hasTransportCost: true,
        ),
      BusinessType.shoes => BusinessConfig._(
          type: type,
          currency: currency,
          defaultUnitType: 'unit',
          wastePercentage: 0,
          hasAreaCalculator: false,
          hasVariants: true,
          hasExpiryDates: false,
          hasBarcode: true,
          hasPriceTiers: false,
          hasTransportCost: false,
        ),
      BusinessType.books => BusinessConfig._(
          type: type,
          currency: currency,
          defaultUnitType: 'unit',
          wastePercentage: 0,
          hasAreaCalculator: false,
          hasVariants: false,
          hasExpiryDates: false,
          hasBarcode: true, // ISBN
          hasPriceTiers: false,
          hasTransportCost: false,
        ),
      BusinessType.clothing => BusinessConfig._(
          type: type,
          currency: currency,
          defaultUnitType: 'unit',
          wastePercentage: 0,
          hasAreaCalculator: false,
          hasVariants: true,
          hasExpiryDates: false,
          hasBarcode: true,
          hasPriceTiers: false,
          hasTransportCost: false,
        ),
      BusinessType.pharmacy => BusinessConfig._(
          type: type,
          currency: currency,
          defaultUnitType: 'unit',
          wastePercentage: 0,
          hasAreaCalculator: false,
          hasVariants: false,
          hasExpiryDates: true,
          hasBarcode: true,
          hasPriceTiers: false,
          hasTransportCost: false,
        ),
      BusinessType.general => BusinessConfig._(
          type: type,
          currency: currency,
          defaultUnitType: 'unit',
          wastePercentage: 0,
          hasAreaCalculator: false,
          hasVariants: false,
          hasExpiryDates: false,
          hasBarcode: true,
          hasPriceTiers: false,
          hasTransportCost: false,
        ),
    };
  }

  String get unitLabel => switch (defaultUnitType) {
    'sqft'  => 'sq ft',
    'sqm'   => 'sq m',
    'kg'    => 'kg',
    'meter' => 'm',
    _       => 'unit',
  };

  bool get isCarpetMode => type == BusinessType.carpet;
}
