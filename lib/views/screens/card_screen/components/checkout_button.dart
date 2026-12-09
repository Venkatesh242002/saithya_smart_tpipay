import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekra/controllers/basic_controller.dart';
import 'package:lekra/controllers/product_controller.dart';
import 'package:lekra/services/constants.dart';
import 'package:lekra/services/theme.dart';
import 'package:lekra/views/screens/address/screen/add_address_screen.dart';
import 'package:lekra/views/screens/checkout/checkout_screen/checkout_screen.dart';

class CheckoutButtonSection extends StatelessWidget {
  const CheckoutButtonSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BasicController>(builder: (basicController) {
      bool isHaveAddress = basicController.addressList.isNotEmpty;
      return GetBuilder<ProductController>(builder: (productController) {
        return GestureDetector(
          onTap: () {
            final hasProducts =
                productController.cardModel?.products?.isNotEmpty ?? false;

            if (!hasProducts) {
              showToast(
                message: "Add Product to Cart",
                toastType: ToastType.info,
              );
              return;
            }

            if (!isHaveAddress) {
              showToast(
                message: "Please add your address first.",
                toastType: ToastType.info,
              );

              navigate(
                context: context,
                page: AddAddressScreen(),
              );
              return;
            }

            navigate(
              context: context,
              page: const CheckoutScreen(),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
                color: primaryColor, borderRadius: BorderRadius.circular(8)),
            child: Center(
              child: Text(
                "Checkout",
                style: Helper(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 16, color: white),
              ),
            ),
          ),
        );
      });
    });
  }
}
