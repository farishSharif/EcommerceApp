import 'package:e_commerce_app_supabase/core/components/custom_card.dart';
import 'package:e_commerce_app_supabase/core/functions/navigate_to.dart';
import 'package:e_commerce_app_supabase/views/admin/ui/admin_dashboard_view.dart';
import 'package:e_commerce_app_supabase/views/auth/login/logic/cubit/authentication_cubit.dart';
import 'package:e_commerce_app_supabase/views/auth/login/ui/login_view.dart';
import 'package:e_commerce_app_supabase/views/orders/ui/my_orders_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthenticationCubit>().userDataModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              elevation: 0,
              color: Colors.grey.shade100,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.grey.shade300,
                      child: const Icon(Icons.person, size: 30),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("\${user?.firstName ?? 'User'} \${user?.lastName ?? ''}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Text("\${user?.email ?? ''}", style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (user?.role == 'admin')
              GestureDetector(
                onTap: () => navigateTo(context, const AdminDashboardView()),
                child: CustomCard(
                  text: "Admin Dashboard",
                  icon: const Icon(Icons.admin_panel_settings, color: Colors.deepPurple),
                ),
              ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => navigateTo(context, const MyOrdersView()),
              child: CustomCard(
                text: "My Orders",
                icon: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                context.read<AuthenticationCubit>().signOut();
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginView()), (route) => false);
              },
              child: CustomCard(
                text: "Sign Out",
                icon: const Icon(Icons.logout, color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
