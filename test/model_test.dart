import 'package:flutter_test/flutter_test.dart';
import 'package:e_commerce_app_supabase/core/models/product_model/product_model.dart';
import 'package:e_commerce_app_supabase/core/models/product_model/favorite_product.dart';
import 'package:e_commerce_app_supabase/core/models/product_model/purchase_table.dart';
import 'package:e_commerce_app_supabase/core/models/user_models.dart';
import 'package:e_commerce_app_supabase/core/models/cart_item_model.dart';
import 'package:e_commerce_app_supabase/core/models/order_model.dart';
import 'package:e_commerce_app_supabase/views/product_details/logic/models/rate_models.dart';

void main() {
  group('ProductModel', () {
    test('fromJson creates a valid ProductModel', () {
      final json = {
        'product_id': 'p1',
        'created_at': '2024-01-15T10:30:00Z',
        'product_name': 'Test Shoes',
        'price': '500000',
        'old_sale': '600000',
        'sale': '20',
        'description': 'A great pair of shoes',
        'category': 'Shoes',
        'image_url': 'https://example.com/shoe.png',
      };

      final product = ProductModel.fromJson(json);

      expect(product.productId, 'p1');
      expect(product.productName, 'Test Shoes');
      expect(product.price, '500000');
      expect(product.category, 'Shoes');
      expect(product.createdAt, isA<DateTime>());
    });

    test('fromJson handles null fields gracefully', () {
      final json = <String, dynamic>{};
      final product = ProductModel.fromJson(json);

      expect(product.productId, isNull);
      expect(product.productName, isNull);
      expect(product.price, isNull);
    });

    test('toJson returns correct map', () {
      final product = ProductModel(
        productId: 'p1',
        productName: 'Hoodie',
        price: '300000',
        category: 'Hoodies',
      );

      final json = product.toJson();

      expect(json['product_id'], 'p1');
      expect(json['product_name'], 'Hoodie');
      expect(json['price'], '300000');
      expect(json['category'], 'Hoodies');
    });
  });

  group('UserDataModel', () {
    test('fromJson creates valid model with all fields', () {
      final json = {
        'id': 'u1',
        'firstName': 'John',
        'lastName': 'Doe',
        'email': 'john@example.com',
        'role': 'admin',
        'is_blocked': false,
      };

      final user = UserDataModel.fromJson(json);

      expect(user.userId, 'u1');
      expect(user.firstName, 'John');
      expect(user.lastName, 'Doe');
      expect(user.email, 'john@example.com');
      expect(user.role, 'admin');
      expect(user.isBlocked, false);
    });

    test('fromJson uses defaults for missing fields', () {
      final json = {
        'id': 'u2',
      };

      final user = UserDataModel.fromJson(json);

      expect(user.userId, 'u2');
      expect(user.firstName, '');
      expect(user.role, 'user');
      expect(user.isBlocked, false);
    });

    test('toJson round-trip', () {
      final user = UserDataModel(
        userId: 'u1',
        firstName: 'Jane',
        lastName: 'Smith',
        email: 'jane@example.com',
        role: 'admin',
        isBlocked: true,
      );

      final json = user.toJson();
      final restored = UserDataModel.fromJson(json);

      expect(restored.userId, user.userId);
      expect(restored.firstName, user.firstName);
      expect(restored.role, user.role);
      expect(restored.isBlocked, user.isBlocked);
    });
  });

  group('FavoriteProduct', () {
    test('fromJson/toJson round-trip', () {
      final json = {
        'id': 'f1',
        'for_user': 'u1',
        'for_product': 'p1',
        'is_favorite': true,
        'created_at': '2024-06-01T12:00:00Z',
      };

      final fav = FavoriteProduct.fromJson(json);
      expect(fav.id, 'f1');
      expect(fav.isFavorite, true);

      final output = fav.toJson();
      expect(output['for_user'], 'u1');
      expect(output['is_favorite'], true);
    });
  });

  group('PurchaseTable', () {
    test('fromJson/toJson round-trip', () {
      final json = {
        'id': 'pt1',
        'for_user': 'u1',
        'is_bought': true,
        'for_product': 'p1',
        'created_at': '2024-06-01T12:00:00Z',
      };

      final purchase = PurchaseTable.fromJson(json);
      expect(purchase.id, 'pt1');
      expect(purchase.isBought, true);

      final output = purchase.toJson();
      expect(output['for_user'], 'u1');
    });
  });

  group('RateModels', () {
    test('fromJson/toJson round-trip', () {
      final json = {
        'id': 'r1',
        'rate': 4,
        'for_user': 'u1',
        'for_product': 'p1',
        'created_at': '2024-06-01T12:00:00Z',
      };

      final rate = RateModels.fromJson(json);
      expect(rate.rate, 4);
      expect(rate.forUser, 'u1');

      final output = rate.toJson();
      expect(output['rate'], 4);
    });
  });

  group('CartItemModel', () {
    test('fromJson creates valid model', () {
      final json = {
        'id': 'c1',
        'for_user': 'u1',
        'for_product': 'p1',
        'quantity': 3,
        'size': 'L',
        'color': 'Blue',
        'created_at': '2024-06-01T12:00:00Z',
      };

      final item = CartItemModel.fromJson(json);
      expect(item.id, 'c1');
      expect(item.quantity, 3);
      expect(item.size, 'L');
      expect(item.color, 'Blue');
    });

    test('totalPrice calculates correctly', () {
      final item = CartItemModel(
        quantity: 2,
        product: ProductModel(price: '100000'),
      );

      expect(item.totalPrice, 200000.0);
    });

    test('totalPrice handles null product price', () {
      final item = CartItemModel(quantity: 1);
      expect(item.totalPrice, 0.0);
    });

    test('toJson returns correct map', () {
      final item = CartItemModel(
        id: 'c1',
        forUser: 'u1',
        forProduct: 'p1',
        quantity: 2,
        size: 'M',
        color: 'Green',
      );

      final json = item.toJson();
      expect(json['for_user'], 'u1');
      expect(json['quantity'], 2);
      expect(json['size'], 'M');
    });
  });

  group('OrderModel', () {
    test('fromJson creates valid model', () {
      final json = {
        'id': 'o1',
        'user_id': 'u1',
        'items': [
          {'for_product': 'p1', 'quantity': 2}
        ],
        'total_amount': 500000.0,
        'status': 'processing',
        'address': {'city': 'New York'},
        'created_at': '2024-06-01T12:00:00Z',
      };

      final order = OrderModel.fromJson(json);
      expect(order.id, 'o1');
      expect(order.status, 'processing');
      expect(order.totalAmount, 500000.0);
      expect(order.items?.length, 1);
    });

    test('fromJson defaults to null status initially based on fromJson', () {
      final json = {'id': 'o2'};
      final order = OrderModel.fromJson(json);
      expect(order.status, isNull); // Model doesn't default it in constructor
    });

    test('toJson round-trip', () {
      final order = OrderModel(
        id: 'o1',
        userId: 'u1',
        totalAmount: 300000,
        status: 'shipped',
      );

      final json = order.toJson();
      expect(json['status'], 'shipped');
      expect(json['total_amount'], 300000);
    });
  });
}
