import 'package:e_commerce_app_supabase/views/notifications/logic/cubit/notification_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () => context.read<NotificationCubit>().markAllAsRead(),
          )
        ],
      ),
      body: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          if (state is NotificationLoading) return const Center(child: CircularProgressIndicator());
          if (state is NotificationError) return Center(child: Text(state.message));

          final notifications = state is NotificationLoaded ? state.notifications : [];
          if (notifications.isEmpty) return const Center(child: Text("No notifications right now."));

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final note = notifications[index];
              final isUnread = !(note.isRead ?? true);
              return Container(
                color: isUnread ? Colors.blue.withOpacity(0.05) : Colors.transparent,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isUnread ? Colors.blue : Colors.grey,
                    child: Icon(note.type == 'order' ? Icons.local_shipping : Icons.notifications, color: Colors.white),
                  ),
                  title: Text(note.title ?? '', style: TextStyle(fontWeight: isUnread ? FontWeight.bold : FontWeight.normal)),
                  subtitle: Text(note.body ?? ''),
                  onTap: () {
                    if (isUnread) {
                      context.read<NotificationCubit>().markAsRead(note.id!);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
