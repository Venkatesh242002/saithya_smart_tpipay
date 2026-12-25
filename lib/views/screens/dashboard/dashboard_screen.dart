import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:lekra/views/screens/dashboard/account_screen/account_screen.dart';
import 'package:lekra/views/screens/dashboard/home_screen/home_screen.dart';
import 'package:lekra/views/screens/dashboard/referral/referral_screen/referral_screen.dart';
import 'package:lekra/views/screens/dashboard/wallet/wallet_screen/wallet_screen.dart';
import 'package:lekra/views/screens/order_screem/screen/order_screen.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../services/theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const List<Widget> _screens = [
    HomeScreen(),
    WalletScreen(),
    OrderScreen(),
    ReferralScreen(),
    AccountScreen(),
  ];

  Future<void> _handleBack(BuildContext context) async {
    final controller = Get.find<DashBoardController>();

    // Return to Home when another tab is active.
    if (controller.dashPage != 0) {
      controller.dashPage = 0;
      controller.update();
      return;
    }

    // Confirm before exiting the application.
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Exit App'),
          content: const Text('Do you want to exit the app?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );

    if (shouldExit == true && context.mounted) {
      SystemNavigator.pop();
    }
  }

  void _onTabSelected(
    DashBoardController controller,
    int index,
  ) {
    if (controller.dashPage == index) return;

    controller.dashPage = index;
    controller.update();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBack(context);
      },
      child: Scaffold(
        body: GetBuilder<DashBoardController>(
          builder: (controller) {
            final index = controller.dashPage >= 0 &&
                    controller.dashPage < _screens.length
                ? controller.dashPage
                : 0;

            return IndexedStack(
              index: index,
              children: _screens,
            );
          },
        ),
        bottomNavigationBar: GetBuilder<DashBoardController>(
          builder: (controller) {
            final selectedIndex = controller.dashPage >= 0 &&
                    controller.dashPage < _screens.length
                ? controller.dashPage
                : 0;

            return SafeArea(
              top: false,
              child: NavigationBarTheme(
                data: NavigationBarThemeData(
                  iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
                    (states) {
                      final isSelected = states.contains(WidgetState.selected);

                      return IconThemeData(
                        size: 23,
                        color: isSelected ? primaryColor : Colors.black54,
                      );
                    },
                  ),
                  labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
                    (states) {
                      final isSelected = states.contains(WidgetState.selected);

                      return TextStyle(
                        fontSize: 11,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? primaryColor : Colors.black54,
                      );
                    },
                  ),
                ),
                child: NavigationBar(
                  height: 68,
                  backgroundColor: backgroundLight,
                  indicatorColor: primaryColor.withValues(alpha: 0.12),
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (index) {
                    _onTabSelected(controller, index);
                  },
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.account_balance_wallet_outlined),
                      selectedIcon: Icon(Icons.account_balance_wallet_rounded),
                      label: 'Wallet',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.shopping_bag_outlined),
                      selectedIcon: Icon(Icons.shopping_bag_rounded),
                      label: 'Orders',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.share_outlined),
                      selectedIcon: Icon(Icons.share_rounded),
                      label: 'Referral',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Account',
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
