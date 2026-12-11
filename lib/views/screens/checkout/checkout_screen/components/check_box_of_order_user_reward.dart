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
            final bool canUseCoins =
                productController.cardModel?.canUseCoins ?? false;

            // Hide the reward section if coins cannot be used.
            if (!canUseCoins) {
              return const SizedBox.shrink();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Available Reward Coins = "
                  "${productController.cardModel?.rewardPointsBalance ?? 0}",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                ),
                Row(
                  children: [
                    Checkbox(
                      value: orderController.userRewordCoinsState,
                      onChanged: (bool? value) async {
                        if (value == null) return;

                        // Update checkbox state.
                        orderController.updateRewordCoinsState(
                          value: value,
                        );
                        if (orderController.userRewordCoinsState) {
                          // Apply or remove reward coins.
                          final result = await orderController.applyCoins();

                          if (result.isSuccess) {
                            // Refresh cart information.
                            await productController.fetchCard(
                              isUserRewardCoin: value,
                            );
                          } else {
                            debugPrint(
                              'Apply coins failed: ${result.message}',
                            );
                          }
                        } else {
                          orderController.removeCoins().then((res) {
                            if (res.isSuccess) {
                              productController.fetchCard(
                                isUserRewardCoin: value,
                              );
                            }
                          });
                        }
                      },
                    ),
                    Text(
                      "You can use 10% Coins",
                      style: Helper(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: greyDark,
                          ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}
