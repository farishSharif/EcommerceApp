import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:e_commerce_app_supabase/core/functions/error_helpers.dart';
import 'package:e_commerce_app_supabase/core/models/cart_item_model.dart';
import 'package:e_commerce_app_supabase/core/sensitive_data.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial()) {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  final SupabaseClient _client = Supabase.instance.client;
  final Razorpay _razorpay = Razorpay();

  String get _userId => _client.auth.currentUser!.id;
  List<CartItemModel> cartItems = [];

  // Temporary holding for order details during payment
  Map<String, dynamic>? _pendingOrderDetails;

  @override
  Future<void> close() {
    _razorpay.clear();
    return super.close();
  }

  Future<void> getCartItems() async {
    emit(CartLoading());
    try {
      final response = await _client
          .from('cart_items')
          .select('*, products_table(*)')
          .eq('for_user', _userId)
          .order('created_at', ascending: false);

      cartItems = (response as List).map((item) {
        // Since we explicitly mapped products_table to matching columns, let's fix json
        final map = Map<String, dynamic>.from(item);
        if (map['products_table'] != null) {
          map['for_product'] = map['products_table'];
        }
        return CartItemModel.fromJson(map);
      }).toList();

      emit(CartLoaded(items: cartItems, totalPrice: _calculateTotal()));
    } catch (e) {
      log('Error fetching cart: \$e');
      emit(CartError(getUserFriendlyError(e)));
    }
  }

  Future<void> addToCart({
    required String productId,
    int quantity = 1,
    String size = 'M',
    String color = 'Black',
  }) async {
    emit(CartOperationLoading());
    try {
      final existing = await _client
          .from('cart_items')
          .select()
          .eq('for_user', _userId)
          .eq('for_product', productId)
          .eq('size', size)
          .eq('color', color)
          .maybeSingle();

      if (existing != null) {
        final newQuantity = (existing['quantity'] as int) + quantity;
        await _client.from('cart_items').update({'quantity': newQuantity}).eq('id', existing['id']);
      } else {
        await _client.from('cart_items').insert({
          'for_user': _userId,
          'for_product': productId,
          'quantity': quantity,
          'size': size,
          'color': color,
        });
      }
      emit(CartOperationSuccess());
      await getCartItems();
    } catch (e) {
      emit(CartOperationFailure(getUserFriendlyError(e)));
    }
  }

  Future<void> removeFromCart(String id) async {
    emit(CartOperationLoading());
    try {
      await _client.from('cart_items').delete().eq('id', id).eq('for_user', _userId);
      emit(CartOperationSuccess());
      await getCartItems();
    } catch (e) {
      emit(CartOperationFailure(getUserFriendlyError(e)));
    }
  }

  Future<void> updateQuantity(String id, int quantity) async {
    try {
      if (quantity <= 0) {
        await removeFromCart(id);
        return;
      }
      await _client.from('cart_items').update({'quantity': quantity}).eq('id', id).eq('for_user', _userId);
      await getCartItems();
    } catch (e) {
      log('Update quantity error: \$e');
    }
  }

  num _calculateTotal() {
    num total = 0;
    for (var item in cartItems) {
      final priceStr = item.product?.price ?? '0';
      final price = double.tryParse(priceStr) ?? 0;
      total += price * item.quantity;
    }
    return total;
  }

  // --- Checkout ---

  Future<void> checkout({
    required String paymentMethod,
    required String shippingAddress,
  }) async {
    if (cartItems.isEmpty) return;

    if (paymentMethod == 'cod') {
      emit(CheckoutLoading());
      try {
        await _createOrderRecord(
          method: 'COD',
          paymentStatus: 'unpaid',
          address: {'full_address': shippingAddress},
          phone: '', // extracted from address in UI if needed, or left empty
        );
        await _clearCart();
        emit(CheckoutSuccess());
      } catch (e) {
        emit(CheckoutFailure(getUserFriendlyError(e)));
      }
    } else if (paymentMethod == 'razorpay') {
      // Initiate Razorpay
      _pendingOrderDetails = {
        'address': {'full_address': shippingAddress},
        'phone': '',
      };
      
      final num total = _calculateTotal();
      var options = {
        'key': razorpayKeyId,
        'amount': (total * 100).toInt(), // in paise
        'name': 'Ecommerce App',
        'description': 'Order Payment',
        'prefill': {
          'contact': '',
          'email': _client.auth.currentUser!.email ?? '',
        }
      };

      try {
        _razorpay.open(options);
      } catch (e) {
        emit(CheckoutFailure(e.toString()));
      }
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    emit(CheckoutLoading());
    try {
      await _createOrderRecord(
        method: 'Online',
        paymentStatus: 'paid',
        paymentId: response.paymentId,
        address: _pendingOrderDetails?['address'] ?? {},
        phone: _pendingOrderDetails?['phone'] ?? '',
      );
      await _clearCart();
      emit(CheckoutSuccess());
    } catch (e) {
      emit(CheckoutFailure(getUserFriendlyError(e)));
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    emit(CheckoutFailure("Payment Failed: \${response.message}"));
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    emit(CheckoutFailure("External wallet selected: \${response.walletName}"));
  }

  Future<void> _createOrderRecord({
    required String method,
    required String paymentStatus,
    String? paymentId,
    required Map<String, dynamic> address,
    required String phone,
  }) async {
    final itemsJson = cartItems.map((e) => e.toJson()).toList();
    final total = _calculateTotal();

    await _client.from('orders').insert({
      'user_id': _userId,
      'total_amount': total,
      'status': 'pending',
      'payment_method': method,
      'payment_status': paymentStatus,
      'payment_id': paymentId,
      'address': address,
      'phone': phone,
      'items': itemsJson,
    });
  }

  Future<void> _clearCart() async {
    try {
      await _client.from('cart_items').delete().eq('for_user', _userId);
      cartItems.clear();
      emit(CartLoaded(items: const [], totalPrice: 0));
    } catch (e) {
      log('Error clearing cart: \$e');
    }
  }
}
