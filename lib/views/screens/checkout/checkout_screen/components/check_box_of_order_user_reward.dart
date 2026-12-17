import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekra/controllers/order_controlller.dart';
import 'package:lekra/controllers/product_controller.dart';
import 'package:lekra/services/constants.dart';
import 'package:lekra/services/theme.dart';

class CheckBoxOfOrderUserReward extends StatelessWidget {
  const CheckBoxOfOrderUserReward({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProductController>(
      builder: (productController) {
        return GetBuilder<OrderController>(
          builder: (orderController) {
            // Handle nullable bool safely.
            final bool canUseBackMoney =
                productController.cardModel?.canUseCashback ?? false;

            // Hide the reward section if coins cannot be used.
            if (!canUseBackMoney) {
              return const SizedBox.shrink();
            }

            return Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFA7F3D0),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.savings_rounded,
                      color: const Color(0xFF065F46)),
                ),
                sizedBoxWidth(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Cash Back money",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                      ),
                      sizedBoxHeight(height: 6),
                      Text(
                        "${productController.cardModel?.availableCashbackFormat ?? "0.00"} of ${productController.cardModel?.cashbackDiscountFormat ?? "0.00"} user",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                              color: greyText2,
                            ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: orderController.userRewordCoinsState,
                  activeTrackColor: primaryColor,
                  onChanged: (value) {
                    orderController.updateRewordCoinsState(value: value);
                    if (value) {
                      orderController.applyCashBackMoney().then((value) {
                        if (value.isSuccess) {
                          productController.fetchCard();
                        }
                      });
                    } else {
                      orderController.removeCashBackMoney().then((value) {
                        if (value.isSuccess) {
                          productController.fetchCard();
                        }
                      });
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
