part of 'cart_cubit.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<CartItemModel> items;
  final num totalPrice;

  CartLoaded({required this.items, required this.totalPrice});
}

class CartError extends CartState {
  final String message;
  CartError(this.message);
}

class CartOperationLoading extends CartState {}
class CartOperationSuccess extends CartState {}
class CartOperationFailure extends CartState {
  final String message;
  CartOperationFailure(this.message);
}

class CheckoutLoading extends CartState {}
class CheckoutSuccess extends CartState {}
class CheckoutFailure extends CartState {
  final String message;
  CheckoutFailure(this.message);
}

class PaymentFailure extends CartState {
  final String message;
  PaymentFailure(this.message);
}
