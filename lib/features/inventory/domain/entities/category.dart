import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final int? id;
  final String businessId;
  final String name;
  final String? description;
  final String colorHex;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Category({
    this.id,
    required this.businessId,
    required this.name,
    this.description,
    this.colorHex = '#534AB7',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, businessId, name, description, colorHex, isActive];
}
