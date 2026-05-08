import 'dart:convert';

class RoomDimension {
  final String label;
  final double lengthM;
  final double widthM;

  const RoomDimension({
    required this.label,
    required this.lengthM,
    required this.widthM,
  });

  double get areaSqM => lengthM * widthM;
  double get areaSqFt => areaSqM * 10.7639;

  Map<String, dynamic> toJson() => {
    'label': label,
    'length': lengthM,
    'width': widthM,
  };

  factory RoomDimension.fromJson(Map<String, dynamic> json) => RoomDimension(
    label: json['label'] as String,
    lengthM: (json['length'] as num).toDouble(),
    widthM: (json['width'] as num).toDouble(),
  );
}

class CarpetCalculator {
  final List<RoomDimension> rooms;
  final List<RoomDimension> cutouts;
  final double wastePercent;
  final double salePricePerSqFt;
  final double trueCostPerSqFt;

  const CarpetCalculator({
    required this.rooms,
    this.cutouts = const [],
    this.wastePercent = 5.0,
    required this.salePricePerSqFt,
    required this.trueCostPerSqFt,
  });

  double get netAreaSqFt {
    final roomTotal = rooms.fold(0.0, (s, r) => s + r.areaSqFt);
    final cutTotal  = cutouts.fold(0.0, (s, c) => s + c.areaSqFt);
    return (roomTotal - cutTotal).clamp(0, double.infinity);
  }

  double get wasteQtySqFt => netAreaSqFt * (wastePercent / 100);
  double get totalSqFt => netAreaSqFt + wasteQtySqFt;
  double get lineTotal => totalSqFt * salePricePerSqFt;
  double get lineCost => totalSqFt * trueCostPerSqFt;
  double get lineProfit => lineTotal - lineCost;

  String roomDimensionsJson() => jsonEncode({
    'rooms': rooms.map((r) => r.toJson()).toList(),
    'cutouts': cutouts.map((c) => c.toJson()).toList(),
    'waste_pct': wastePercent,
  });
}
