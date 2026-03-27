import 'package:e_commerce_app_supabase/core/models/cart_item_model.dart';
import 'package:e_commerce_app_supabase/core/models/user_models.dart';

class OrderModel {
  String? id;
  String? userId;
  num? totalAmount;
  String? status;
  String? paymentMethod;
  String? paymentStatus;
  String? paymentId;
  Map<String, dynamic>? address;
  String? phone;
  List<CartItemModel>? items;
  DateTime? createdAt;
  
  // Joins
  UserDataModel? userContext;

  OrderModel({
    this.id,
    this.userId,
    this.totalAmount,
    this.status,
    this.paymentMethod,
    this.paymentStatus,
    this.paymentId,
    this.address,
    this.phone,
    this.items,
    this.createdAt,
    this.userContext,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String?,
      totalAmount: json['total_amount'] as num?,
      status: json['status'] as String?,
      paymentMethod: json['payment_method'] as String?,
      paymentStatus: json['payment_status'] as String?,
      paymentId: json['payment_id'] as String?,
      address: json['address'] as Map<String, dynamic>?,
      phone: json['phone'] as String?,
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      userContext: json['users'] != null 
          ? UserDataModel.fromJson(json['users']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'total_amount': totalAmount,
    'status': status,
    'payment_method': paymentMethod,
    'payment_status': paymentStatus,
    'payment_id': paymentId,
    'address': address,
    'phone': phone,
    // Note: Items to JSON typically handled dynamically or by creating a toJson in CartItemModel
    'items': items?.map((i) => i.toJson()).toList(),
    'created_at': createdAt?.toIso8601String(),
  };
}
