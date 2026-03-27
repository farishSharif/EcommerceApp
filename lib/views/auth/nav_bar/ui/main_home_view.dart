import 'package:e_commerce_app_supabase/views/cart/logic/cubit/cart_cubit.dart';
import 'package:e_commerce_app_supabase/views/cart/ui/cart_view.dart';
import 'package:e_commerce_app_supabase/views/home/ui/home_view.dart';
import 'package:e_commerce_app_supabase/views/notifications/logic/cubit/notification_cubit.dart';
import 'package:e_commerce_app_supabase/views/orders/logic/cubit/order_cubit.dart';
import 'package:e_commerce_app_supabase/views/profiles/ui/profile_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:e_commerce_app_supabase/core/functions/app_colors.dart';

class MainHomeView extends StatefulWidget {
  const MainHomeView({super.key});

  @override
  State<MainHomeView> createState() => _MainHomeViewState();
}

class _MainHomeViewState extends State<MainHomeView> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeView(),
    CartView(),
    const ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => NotificationCubit()..listenToNotifications()),
        BlocProvider(create: (context) => OrderCubit()..fetchMyOrders()),
        BlocProvider(create: (context) => CartCubit()..getCartItems()),
      ],
      child: Scaffold(
        body: _screens[_selectedIndex],
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                blurRadius: 20,
                color: Colors.black.withOpacity(.1),
              )
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8),
              child: GNav(
                rippleColor: Colors.grey[300]!,
                hoverColor: Colors.grey[100]!,
                gap: 8,
                activeColor: Colors.white,
                iconSize: 24,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                duration: const Duration(milliseconds: 400),
                tabBackgroundColor: AppColors.primaryColor,
                color: Colors.black,
                tabs: const [
                  GButton(
                    icon: Icons.home_outlined,
                    text: 'Home',
                  ),
                  GButton(
                    icon: Icons.shopping_cart_outlined,
                    text: 'Cart',
                  ),
                  GButton(
                    icon: Icons.person_outline,
                    text: 'Profile',
                  ),
                ],
                selectedIndex: _selectedIndex,
                onTabChange: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
