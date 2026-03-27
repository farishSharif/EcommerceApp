import 'dart:async';
import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:e_commerce_app_supabase/core/models/notification_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit() : super(NotificationInitial());

  final _client = Supabase.instance.client;
  StreamSubscription? _subscription;
  
  List<NotificationModel> _notifications = [];

  void listenToNotifications() {
    emit(NotificationLoading());
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    _subscription = _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .listen((data) {
          _notifications = data.map((n) => NotificationModel.fromJson(n)).toList();
          emit(NotificationLoaded(_notifications));
        }, onError: (error) {
          log('Notification stream error: \$error');
          emit(NotificationError('Failed to load notifications'));
        });
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      log('Error marking as read: \$e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;
      
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (e) {
      log('Error marking all as read: \$e');
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
