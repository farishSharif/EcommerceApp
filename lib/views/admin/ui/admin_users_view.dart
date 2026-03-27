import 'package:e_commerce_app_supabase/core/components/custom_circle_proIndicator.dart';
import 'package:e_commerce_app_supabase/core/components/custom_derlight_bar.dart';
import 'package:e_commerce_app_supabase/core/functions/app_colors.dart';
import 'package:e_commerce_app_supabase/core/models/user_models.dart';
import 'package:e_commerce_app_supabase/views/admin/logic/cubit/admin_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminUsersView extends StatefulWidget {
  const AdminUsersView({super.key});

  @override
  State<AdminUsersView> createState() => _AdminUsersViewState();
}

class _AdminUsersViewState extends State<AdminUsersView> {
  @override
  void initState() {
    super.initState();
    context.read<AdminCubit>().loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Management"),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<AdminCubit, AdminState>(
        listener: (context, state) {
          if (state is UserUpdated) {
            showCustomDelightToastBar(
                context, "User updated!", Icon(Icons.check, color: Colors.green));
          }
        },
        builder: (context, state) {
          if (state is UsersLoading || state is UserUpdating) {
            return const Center(child: CustomCircleProgIndicator());
          }

          final users = context.read<AdminCubit>().allUsers;

          if (users.isEmpty) {
            return const Center(child: Text("No users found"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              return _userTile(context, users[index]);
            },
          );
        },
      ),
    );
  }

  Widget _userTile(BuildContext context, UserDataModel user) {
    final isAdmin = user.role == 'admin';
    final isBlocked = user.isBlocked;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isBlocked ? Colors.red.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: isAdmin
                    ? Colors.deepPurple.shade100
                    : Colors.blue.shade100,
                child: Icon(
                  isAdmin ? Icons.admin_panel_settings : Icons.person,
                  color: isAdmin ? Colors.deepPurple : Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "${user.firstName} ${user.lastName}",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        if (isBlocked) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              "BLOCKED",
                              style: TextStyle(
                                  color: Colors.white, fontSize: 10),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    Text(
                      "Role: ${user.role}",
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Block/Unblock
              TextButton.icon(
                onPressed: () {
                  context.read<AdminCubit>().toggleBlockUser(
                      user.userId, !user.isBlocked);
                },
                icon: Icon(
                  isBlocked ? Icons.lock_open : Icons.block,
                  size: 18,
                  color: isBlocked ? Colors.green : Colors.red,
                ),
                label: Text(
                  isBlocked ? "Unblock" : "Block",
                  style: TextStyle(
                      color: isBlocked ? Colors.green : Colors.red),
                ),
              ),
              const SizedBox(width: 8),
              // Toggle role
              TextButton.icon(
                onPressed: () {
                  final newRole = isAdmin ? 'user' : 'admin';
                  context
                      .read<AdminCubit>()
                      .updateUserRole(user.userId, newRole);
                },
                icon: Icon(
                  isAdmin ? Icons.person : Icons.admin_panel_settings,
                  size: 18,
                  color: Colors.deepPurple,
                ),
                label: Text(
                  isAdmin ? "Remove Admin" : "Make Admin",
                  style: const TextStyle(color: Colors.deepPurple),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
