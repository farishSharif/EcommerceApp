part of 'order_cubit.dart';

abstract class OrderState {}

class OrderInitial extends OrderState {}

class OrdersLoading extends OrderState {}

class OrdersLoaded extends OrderState {
  final List<OrderModel> orders;
  OrdersLoaded(this.orders);
}

class OrdersError extends OrderState {
  final String message;
  OrdersError(this.message);
}

class OrderActionLoading extends OrderState {}
class OrderActionSuccess extends OrderState {}
class OrderActionFailure extends OrderState {
  final String message;
  OrderActionFailure(this.message);
}
