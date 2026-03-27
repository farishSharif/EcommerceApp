import 'dart:io';
import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:e_commerce_app_supabase/core/functions/error_helpers.dart';
import 'package:e_commerce_app_supabase/core/models/order_model.dart';
import 'package:e_commerce_app_supabase/core/models/product_model/product_model.dart';
import 'package:e_commerce_app_supabase/core/models/user_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
part 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  AdminCubit() : super(AdminInitial());

  final SupabaseClient _client = Supabase.instance.client;

  // ─── Dashboard Stats ──────────────────────────────────────
  int totalUsers = 0;
  int totalOrders = 0;
  num totalRevenue = 0;

  Future<void> loadDashboardStats() async {
    emit(DashboardLoading());
    try {
      final usersRes = await _client.from('users').select('id');
      totalUsers = (usersRes as List).length;

      final ordersRes = await _client.from('orders').select('total_amount, status');
      final orders = ordersRes as List;
      totalOrders = orders.length;

      totalRevenue = 0;
      for (var o in orders) {
        if (o['status'] != 'cancelled') {
          totalRevenue += (o['total_amount'] as num);
        }
      }

      emit(DashboardLoaded());
    } catch (e) {
      log('Dashboard error: \$e');
      emit(DashboardError(getUserFriendlyError(e)));
    }
  }

  // ─── Product Management ────────────────────────────────────
  List<ProductModel> allProducts = [];

  Future<void> loadProducts() async {
    emit(ProductsLoading());
    try {
      final response = await _client.from('products_table').select('*').order('created_at', ascending: false);
      allProducts = (response as List).map((p) => ProductModel.fromJson(p)).toList();
      emit(ProductsLoaded(allProducts));
    } catch (e) {
      emit(ProductsError(getUserFriendlyError(e)));
    }
  }

  Future<void> createProduct(Map<String, dynamic> data) async {
    emit(ProductSaving());
    try {
      await _client.from('products_table').insert(data);
      emit(ProductSaved());
      await loadProducts();
    } catch (e) {
      emit(ProductsError(getUserFriendlyError(e)));
    }
  }

  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    emit(ProductSaving());
    try {
      await _client.from('products_table').update(data).eq('product_id', productId);
      emit(ProductSaved());
      await loadProducts();
    } catch (e) {
      emit(ProductsError(getUserFriendlyError(e)));
    }
  }

  Future<void> deleteProduct(String productId) async {
    emit(ProductSaving());
    try {
      await _client.from('products_table').delete().eq('product_id', productId);
      emit(ProductDeleted());
      await loadProducts();
    } catch (e) {
      emit(ProductsError(getUserFriendlyError(e)));
    }
  }

  Future<String?> uploadProductImage(File imageFile) async {
    emit(ProductSaving());
    try {
      final fileName = "\${DateTime.now().millisecondsSinceEpoch}_\${imageFile.path.split('/').last}";
      await _client.storage.from('product-images').upload(fileName, imageFile);
      final publicUrl = _client.storage.from('product-images').getPublicUrl(fileName);
      emit(ProductSaved()); 
      return publicUrl;
    } catch (e) {
      emit(ProductsError(getUserFriendlyError(e)));
      return null;
    }
  }

  // ─── Order Management ──────────────────────────────────────
  List<OrderModel> allOrders = [];

  Future<void> loadOrders() async {
    emit(OrdersLoading());
    try {
      final response = await _client.from('orders').select('*, users(*)').order('created_at', ascending: false);
      allOrders = (response as List).map((o) => OrderModel.fromJson(o)).toList();
      emit(OrdersLoaded(allOrders));
    } catch (e) {
      emit(OrdersError(getUserFriendlyError(e)));
    }
  }

  Future<void> updateOrderStatus(String orderId, String newStatus, String userId) async {
    emit(OrderSaving());
    try {
      await _client.from('orders').update({'status': newStatus}).eq('id', orderId);
      
      // Auto-insert notification
      String body = '';
      if (newStatus == 'processing') body = 'Your order is now being processed!';
      else if (newStatus == 'shipped') body = 'Your order has been shipped!';
      else if (newStatus == 'delivered') body = 'Your order has been delivered Successfully!';
      else if (newStatus == 'cancelled') body = 'Your order has been cancelled.';
      
      if (body.isNotEmpty) {
        await _client.from('notifications').insert({
          'user_id': userId,
          'title': 'Order Status Update',
          'body': body,
          'type': 'order',
          'order_id': orderId,
        });
      }

      emit(OrderSaved());
      await loadOrders();
    } catch (e) {
      emit(OrdersError(getUserFriendlyError(e)));
    }
  }

  // ─── User Management ───────────────────────────────────────
  List<UserDataModel> allUsers = [];

  Future<void> loadUsers() async {
    emit(UsersLoading());
    try {
      final response = await _client.from('users').select('*').order('created_at', ascending: false);
      allUsers = (response as List).map((u) => UserDataModel.fromJson(u)).toList();
      emit(UsersLoaded(allUsers));
    } catch (e) {
      emit(UsersError(getUserFriendlyError(e)));
    }
  }

  Future<void> toggleBlockUser(String userId, bool isBlocked) async {
    emit(UserSaving());
    try {
      await _client.from('users').update({'is_blocked': !isBlocked}).eq('id', userId);
      emit(UserSaved());
      await loadUsers();
    } catch (e) {
      emit(UsersError(getUserFriendlyError(e)));
    }
  }

  Future<void> updateUserRole(String userId, String role) async {
    emit(UserSaving());
    try {
      await _client.from('users').update({'role': role}).eq('id', userId);
      emit(UserSaved());
      await loadUsers();
    } catch (e) {
      emit(UsersError(getUserFriendlyError(e)));
    }
  }

  int get totalProducts => allProducts.length;
  
  List<ProductModel> get topSellingProducts => allProducts;
  
  Map<String, double> get revenueByMonth {
    Map<String, double> revenue = {};
    for (var o in allOrders) {
      if (o.createdAt != null && o.status == 'delivered') {
        String month = "\${o.createdAt!.year}-\${o.createdAt!.month.toString().padLeft(2, '0')}";
        revenue[month] = (revenue[month] ?? 0) + (o.totalAmount ?? 0);
      }
    }
    return revenue;
  }
}
