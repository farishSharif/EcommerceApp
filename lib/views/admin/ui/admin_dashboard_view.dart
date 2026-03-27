import 'package:e_commerce_app_supabase/core/components/custom_circle_proIndicator.dart';
import 'package:e_commerce_app_supabase/core/functions/app_colors.dart';
import 'package:e_commerce_app_supabase/core/functions/format_currency.dart';
import 'package:e_commerce_app_supabase/core/functions/navigate_to.dart';
import 'package:e_commerce_app_supabase/views/admin/logic/cubit/admin_cubit.dart';
import 'package:e_commerce_app_supabase/views/admin/ui/admin_analytics_view.dart';
import 'package:e_commerce_app_supabase/views/admin/ui/admin_orders_view.dart';
import 'package:e_commerce_app_supabase/views/admin/ui/admin_products_view.dart';
import 'package:e_commerce_app_supabase/views/admin/ui/admin_users_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminCubit()..loadDashboardStats(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Admin Dashboard"),
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: BlocBuilder<AdminCubit, AdminState>(
          builder: (context, state) {
            if (state is DashboardLoading) {
              return const Center(child: CustomCircleProgIndicator());
            }

            final cubit = context.read<AdminCubit>();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Cards
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      _statCard(
                        "Total Revenue",
                        "${formatCurrency(cubit.totalRevenue.toString())} VND",
                        Icons.attach_money,
                        Colors.green,
                      ),
                      _statCard(
                        "Total Users",
                        "${cubit.totalUsers}",
                        Icons.people,
                        Colors.blue,
                      ),
                      _statCard(
                        "Total Orders",
                        "${cubit.totalOrders}",
                        Icons.shopping_bag,
                        Colors.orange,
                      ),
                      _statCard(
                        "Total Products",
                        "${cubit.totalProducts}",
                        Icons.inventory,
                        Colors.purple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Quick Actions
                  const Text(
                    "Management",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _menuCard(
                    context,
                    "Product Management",
                    "Create, edit, delete products",
                    Icons.inventory_2,
                    Colors.deepPurple,
                    () => navigateTo(
                      context,
                      BlocProvider.value(
                        value: cubit,
                        child: const AdminProductsView(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _menuCard(
                    context,
                    "Order Management",
                    "View and update orders",
                    Icons.receipt_long,
                    Colors.teal,
                    () => navigateTo(
                      context,
                      BlocProvider.value(
                        value: cubit,
                        child: const AdminOrdersView(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _menuCard(
                    context,
                    "User Management",
                    "View, block users, assign roles",
                    Icons.manage_accounts,
                    Colors.indigo,
                    () => navigateTo(
                      context,
                      BlocProvider.value(
                        value: cubit,
                        child: const AdminUsersView(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _menuCard(
                    context,
                    "Analytics",
                    "Sales graphs, revenue charts",
                    Icons.analytics,
                    Colors.amber.shade700,
                    () => navigateTo(
                      context,
                      BlocProvider.value(
                        value: cubit,
                        child: const AdminAnalyticsView(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Top Selling Products
                  if (cubit.topSellingProducts.isNotEmpty) ...[
                    const Text(
                      "Top Selling Products",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    ...cubit.topSellingProducts.map((product) => ListTile(
                      leading: const Icon(Icons.star, color: Colors.amber),
                      title: Text(product.productName ?? 'Unknown'),
                      subtitle: Text("${formatCurrency(product.price)} VND"),
                    )),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey.shade400, size: 16),
          ],
        ),
      ),
    );
  }
}
