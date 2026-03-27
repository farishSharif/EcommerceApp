import 'package:e_commerce_app_supabase/core/functions/app_colors.dart';
import 'package:e_commerce_app_supabase/core/functions/navigate_to.dart';
import 'package:e_commerce_app_supabase/views/cart/logic/cubit/cart_cubit.dart';
import 'package:e_commerce_app_supabase/views/cart/ui/checkout_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Cart", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state is CartLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final cartItems = context.watch<CartCubit>().cartItems;
          
          if (cartItems.isEmpty) {
            return const Center(child: Text("Your cart is empty."));
          }

          final totalPrice = context.watch<CartCubit>().cartItems.fold<double>(
            0, (prev, item) => prev + (double.tryParse(item.product?.price ?? '0') ?? 0) * item.quantity
          );

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(item.product?.imageUrl ?? 'https://via.placeholder.com/150'),
                          backgroundColor: Colors.transparent,
                        ),
                        title: Text(item.product?.productName ?? 'Unknown'),
                        subtitle: Text("Size: \${item.size} | Color: \${item.color}\\nQty: \${item.quantity}"),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => context.read<CartCubit>().removeFromCart(item.id!),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.grey.shade300, blurRadius: 10, offset: const Offset(0, -5))
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Total Price", style: TextStyle(color: Colors.grey)),
                        Text("\$$totalPrice", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      ),
                      onPressed: () => navigateTo(context, CheckoutView(totalAmount: totalPrice)),
                      child: const Text("Checkout", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
              )
            ],
          );
        },
      ),
    );
  }
}
