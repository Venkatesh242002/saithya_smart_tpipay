// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekra/controllers/auth_controller.dart';
import 'package:lekra/controllers/basic_controller.dart';
import 'package:lekra/data/models/response/response_model.dart';
// import 'package:lekra/firebase/block_screen.dart';
import 'package:lekra/services/theme.dart';
import 'package:lekra/views/screens/auth_screens/login_screen.dart';
import 'package:lekra/views/screens/dashboard/dashboard_screen.dart';
import 'package:lekra/views/screens/dashboard/wallet/create_wallet_pin_screen/wallet_create_pin_screen.dart';
import 'package:lekra/views/screens/splash_screen/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../generated/assets.dart';
import '../../../services/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkAuth();
    });
  }

  void _goTo(Widget page) {
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => page),
      (route) => false,
    );
  }

  Future<void> checkAuth() async {
    try {
      // Keep splash visible for at least 1.5s while running checks
      final delayFuture = Future.delayed(const Duration(milliseconds: 1500));

      // 1. Optional app block check
      if (Get.isRegistered<BasicController>()) {
        // final basicController = Get.find<BasicController>();
        // await basicController.isCheckApp();
        //
        // final bool isBlock = basicController.blockModel?.isBlock ?? false;
        // final bool isTimeBlock = basicController.blockModel?.timeBlock ?? false;
        // log("isBlock == $isBlock, isTimeBlock == $isTimeBlock");
        //
        // if (isBlock) {
        //   _goTo(const FlashMessageScreen());
        //   return;
        // }
        //
        // if (isTimeBlock) {
        //   basicController.startRandomCloseTimer();
        // }
      }

      // 2. Check onboarding / demo flag (independent of BasicController)
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final bool isDemoShow =
          sharedPreferences.getBool(AppConstants.isDemoShowKey) ?? false;
      log("isDemoShow == $isDemoShow");

      await delayFuture;
      if (!mounted) return;

      // 3. Check AuthController & token
      if (!Get.isRegistered<AuthController>()) {
        _goTo(isDemoShow ? const LoginScreen() : const OnboardingScreen());
        return;
      }

      final authController = Get.find<AuthController>();
      final String token = authController.getUserToken();

      if (token.isEmpty) {
        _goTo(isDemoShow ? const LoginScreen() : const OnboardingScreen());
        return;
      }

      // 4. Fetch profile if token exists
      bool isTimedOut = false;
      final response = await authController.fetchUserProfile().timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          isTimedOut = true;
          return ResponseModel(false, "Request timed out");
        },
      );

      if (!mounted) return;

      if (response.isSuccess) {
        if (authController.userModel?.isPhoneVerified == false) {
          _goTo(const LoginScreen());
          showToast(
            message: "Please verify phone number to continue",
            toastType: ToastType.warning,
          );
          return;
        }

        if (authController.userModel?.walletPinSet ?? false) {
          _goTo(const DashboardScreen());
        } else {
          _goTo(WalletCreatePinScreen(firstTimeSetPin: true));
        }
      } else if (isTimedOut) {
        // Don't log the user out on a slow network—send to Login or Dashboard as needed
        showToast(
          message: "Slow connection. Please try again.",
          toastType: ToastType.warning,
        );
        _goTo(const LoginScreen());
      } else {
        // Invalid / expired session
        await authController.logout();
        _goTo(const LoginScreen());
      }
    } catch (e) {
      log("Error during splash navigation: $e");
      _goTo(const LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox(
        width: size.width,
        height: size.height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacer(),
            Image.asset(
              Assets.imagesOnlyLogo,
              height: size.height * 0.25,
              width: size.height * 0.25,
              errorBuilder: (_, __, ___) => Icon(
                Icons.shopping_bag_outlined,
                size: 80,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppConstants.appName,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 26.0,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
            ),
            const SizedBox(height: 30),
            CircularProgressIndicator(color: primaryColor),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
