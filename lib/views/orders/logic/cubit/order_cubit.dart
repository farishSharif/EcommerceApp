import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:e_commerce_app_supabase/core/functions/error_helpers.dart';
import 'package:e_commerce_app_supabase/core/models/order_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit() : super(OrderInitial());

  final _client = Supabase.instance.client;

  Future<void> fetchMyOrders() async {
    emit(OrdersLoading());
    try {
      final userId = _client.auth.currentUser!.id;
      final response = await _client
          .from('orders')
          .select('*')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final List<OrderModel> orders = (response as List)
          .map((data) => OrderModel.fromJson(data))
          .toList();

      emit(OrdersLoaded(orders));
    } catch (e) {
      log('Fetch orders error: \$e');
      emit(OrdersError(getUserFriendlyError(e)));
    }
  }

  Future<void> cancelOrder(String orderId) async {
    emit(OrderActionLoading());
    try {
      // Only pending orders can be safely cancelled casually by user
      await _client
          .from('orders')
          .update({'status': 'cancelled'})
          .eq('id', orderId)
          .eq('status', 'pending');
          
      emit(OrderActionSuccess());
      await fetchMyOrders();
    } catch (e) {
      log('Cancel order error: \$e');
      emit(OrderActionFailure(getUserFriendlyError(e)));
    }
  }
}
