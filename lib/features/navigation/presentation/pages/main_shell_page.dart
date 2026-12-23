import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../cart/cart.dart';
import '../../../home/home.dart';
import '../../../products/products.dart';
import '../../../profile/profile.dart';
import '../bloc/nav_bloc.dart';
import '../bloc/nav_event.dart';
import '../bloc/nav_state.dart';

/// Root shell hosting the 4 tabs and floating glassmorphic bottom nav bar.
class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  static const List<Widget> _tabs = [
    HomePage(),
    ProductsPage(),
    CartPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartBadge = context.select<CartBloc, int>(
      (b) => b.state.localItemCount,
    );

    return BlocBuilder<NavBloc, NavState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              IndexedStack(index: state.selectedIndex, children: _tabs),
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSpacing.lg,
                child: Center(
                  child: FloatingGlassBottomNav(
                    currentIndex: state.selectedIndex,
                    badges: {2: cartBadge},
                    onChanged: (index) =>
                        context.read<NavBloc>().add(NavTabChanged(index)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
