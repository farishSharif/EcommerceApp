import 'package:e_commerce_app_supabase/core/components/custom_textfield.dart';
import 'package:e_commerce_app_supabase/core/functions/navigate_to.dart';
import 'package:e_commerce_app_supabase/views/home/logic/cubit/home_cubit.dart';
import 'package:e_commerce_app_supabase/views/notifications/logic/cubit/notification_cubit.dart';
import 'package:e_commerce_app_supabase/views/notifications/ui/notifications_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_app_supabase/core/functions/app_colors.dart';
import 'widgets/categories/categori_session.dart';
import 'widgets/top_selling_view.dart';
import 'widgets/sell_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.thirdColor,
                      backgroundImage: AssetImage("assets/login_images/logo.png"),
                    ),
                    BlocBuilder<NotificationCubit, NotificationState>(
                      builder: (context, state) {
                        int unreadCount = 0;
                        if (state is NotificationLoaded) {
                          unreadCount = state.notifications.where((n) => !(n.isRead ?? true)).length;
                        }
                        return Stack(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.thirdColor,
                              child: IconButton(
                                onPressed: () {
                                  navigateTo(context, const NotificationsView());
                                },
                                icon: const Icon(Icons.notifications_outlined, color: Colors.black),
                              ),
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '\$unreadCount',
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              )
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: CustomTextField(
                  hintText: "Search here...",
                  prefixIcon: const Icon(Icons.search),
                  keyboardType: TextInputType.text,
                  onChanged: (val) {
                    context.read<HomeCubit>().searchProducts(val);
                  },
                ),
              ),
              const CategorySession(),
              const SizedBox(height: 10),
              const SellProductCard(),
              const SizedBox(height: 10),
              BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  if (state is GetDataSuccess) {
                    return TopSellingView(products: state.products);
                  }
                  return const SizedBox();
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
