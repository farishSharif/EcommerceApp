part of 'admin_cubit.dart';

sealed class AdminState {}

final class AdminInitial extends AdminState {}

// Dashboard
final class DashboardLoading extends AdminState {}
final class DashboardLoaded extends AdminState {}
final class DashboardError extends AdminState {
  final String message;
  DashboardError(this.message);
}

// Products
final class ProductsLoading extends AdminState {}
final class ProductsLoaded extends AdminState {
  final List<ProductModel> products;
  ProductsLoaded(this.products);
}
final class ProductsError extends AdminState {
  final String message;
  ProductsError(this.message);
}
final class ProductSaving extends AdminState {}
final class ProductSaved extends AdminState {}
final class ProductDeleted extends AdminState {}

// Orders
final class OrdersLoading extends AdminState {}
final class OrdersLoaded extends AdminState {
  final List<OrderModel> orders;
  OrdersLoaded(this.orders);
}
final class OrdersError extends AdminState {
  final String message;
  OrdersError(this.message);
}
final class OrderUpdating extends AdminState {}
final class OrderUpdated extends AdminState {}
final class OrderSaving extends AdminState {}
final class OrderSaved extends AdminState {}

// Users
final class UsersLoading extends AdminState {}
final class UsersLoaded extends AdminState {
  final List<UserDataModel> users;
  UsersLoaded(this.users);
}
final class UsersError extends AdminState {
  final String message;
  UsersError(this.message);
}
final class UserUpdating extends AdminState {}
final class UserUpdated extends AdminState {}
final class UserSaving extends AdminState {}
final class UserSaved extends AdminState {}
