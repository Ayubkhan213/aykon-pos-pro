import 'package:equatable/equatable.dart';
import '../../../inventory/domain/entities/product.dart';
import '../../../inventory/domain/entities/variant.dart';

class CartItem extends Equatable {
  final String id;
  final Product product;
  final ProductVariant? variant;
  final double quantity;
  final double unitPrice;
  final double? roomWidth;
  final double? roomLength;

  const CartItem({
    required this.id,
    required this.product,
    this.variant,
    required this.quantity,
    required this.unitPrice,
    this.roomWidth,
    this.roomLength,
  });

  double get total => quantity * unitPrice;

  CartItem copyWith({
    double? quantity,
    double? unitPrice,
  }) {
    return CartItem(
      id: id,
      product: product,
      variant: variant,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      roomWidth: roomWidth,
      roomLength: roomLength,
    );
  }

  @override
  List<Object?> get props => [id, product, variant, quantity, unitPrice, roomWidth, roomLength];
}
