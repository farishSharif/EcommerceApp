import 'package:e_commerce_app_supabase/core/models/product_model/product_model.dart';

class CartItemModel {
  String? id;
  String? forUser;
  String? forProduct;
  int quantity;
  String? size;
  String? color;
  DateTime? createdAt;
  ProductModel? product;

  CartItemModel({
    this.id,
    this.forUser,
    this.forProduct,
    this.quantity = 1,
    this.size,
    this.color,
    this.createdAt,
    this.product,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] as String?,
      forUser: json['for_user'] as String?,
      forProduct: json['for_product'] as String?,
      quantity: json['quantity'] as int? ?? 1,
      size: json['size'] as String?,
      color: json['color'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      product: json['for_product'] is Map<String, dynamic>
          ? ProductModel.fromJson(json['for_product'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'for_user': forUser,
    'for_product': forProduct,
    'quantity': quantity,
    'size': size,
    'color': color,
    'created_at': createdAt?.toIso8601String(),
  };

  /// Total price for this cart item
  double get totalPrice {
    final price = double.tryParse(product?.price ?? '0') ?? 0;
    return price * quantity;
  }
}
