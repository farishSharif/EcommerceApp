import 'package:e_commerce_app_supabase/views/orders/logic/cubit/order_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyOrdersView extends StatelessWidget {
  const MyOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<OrderCubit>().fetchMyOrders();
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Orders", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: BlocBuilder<OrderCubit, OrderState>(
        builder: (context, state) {
          if (state is OrdersLoading) return const Center(child: CircularProgressIndicator());
          if (state is OrdersError) return Center(child: Text(state.message));
          
          final orders = context.watch<OrderCubit>().state is OrdersLoaded 
              ? (context.watch<OrderCubit>().state as OrdersLoaded).orders 
              : [];

          if (orders.isEmpty) return const Center(child: Text("You have no orders yet."));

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
                      const SizedBox(height: 8),
                      Text("Status: \${order.status?.toUpperCase()}", style: TextStyle(color: _getStatusColor(order.status))),
                      const SizedBox(height: 8),
                      Text("Payment: \${order.paymentMethod} (\${order.paymentStatus})", style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      if (order.status == 'pending')
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => context.read<OrderCubit>().cancelOrder(order.id!),
                            child: const Text("Cancel Order", style: TextStyle(color: Colors.red)),
                          ),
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

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'processing': return Colors.blue;
      case 'shipped': return Colors.purple;
      case 'delivered': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.black;
    }
  }
}
