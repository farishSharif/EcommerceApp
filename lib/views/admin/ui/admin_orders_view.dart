import 'package:e_commerce_app_supabase/views/admin/logic/cubit/admin_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminOrdersView extends StatelessWidget {
  const AdminOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<AdminCubit>().loadOrders();
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Orders", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state is OrdersLoading) return const Center(child: CircularProgressIndicator());
          
          final orders = context.watch<AdminCubit>().allOrders;
          if (orders.isEmpty) return const Center(child: Text("No orders found."));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Order #\${order.id?.substring(0, 8)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("\$\${order.totalAmount}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                        ],
                      ),
                      const Divider(),
                      Text("Customer: \${user?.firstName ?? ''} \${user?.lastName ?? ''} (\${user?.email ?? ''})"),
                      const SizedBox(height: 8),
                      Text("Payment: \${order.paymentMethod} (\${order.paymentStatus})"),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Text("Status: ", style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: order.status,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'pending', child: Text("Pending")),
                                DropdownMenuItem(value: 'processing', child: Text("Processing")),
                                DropdownMenuItem(value: 'shipped', child: Text("Shipped")),
                                DropdownMenuItem(value: 'delivered', child: Text("Delivered")),
                                DropdownMenuItem(value: 'cancelled', child: Text("Cancelled")),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  context.read<AdminCubit>().updateOrderStatus(order.id!, val, order.userId!);
                                }
                              },
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
