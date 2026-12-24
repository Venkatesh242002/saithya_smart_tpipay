import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:lekra/controllers/order_controlller.dart';
import 'package:lekra/services/constants.dart';
import 'package:lekra/services/date_formatters_and_converters.dart';
import 'package:lekra/services/theme.dart' as AppColors;
import 'package:lekra/services/theme.dart';
import 'package:lekra/views/screens/order_screem/screen/order_details_screen.dart';

class OrderBookingPriceDetailsContainer extends StatelessWidget {
  const OrderBookingPriceDetailsContainer({
    super.key,
    required this.widget,
  });

  final OrderDetailsScreen widget;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(
      builder: (controller) {
        final order = controller.selectOrder ?? widget.orderModel;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: greyBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormatters().dateTime.format(
                                order.createdAt?.toLocal() ?? DateTime.now(),
                              ),
                          style: Helper(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.secondaryColor,
                              ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Order ID",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Text(
                        //   "#${order.id ?? '-'}",
                        //   style: Helper(context).textTheme.bodyMedium?.copyWith(
                        //         fontWeight: FontWeight.bold,
                        //         fontSize: 18,
                        //       ),
                        // ),
                        if (order.orderNumber != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            order.orderNumber!,
                            style:
                                Helper(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.primaryColor,
                    size: 30,
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(color: grey),
              ),
              _priceRow(
                context,
                "Subtotal",
                order.subtotalFormat,
                order.subtotal,
              ),
              const SizedBox(height: 10),
              _priceRow(
                context,
                "Discount",
                "- ${order.discountFormat}",
                order.discount,
                valueColor: Colors.green,
              ),
              const SizedBox(height: 10),
              _priceRow(
                context,
                "Delivery Charge",
                order.deliveryChargeFormat,
                order.deliveryCharge,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: grey),
              ),
              _priceRow(
                context,
                "Total Amount",
                order.totalPriceFormat,
                order.totalPrice,
                isTotal: true,
                valueColor: AppColors.primaryColor,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _priceRow(
    BuildContext context,
    String label,
    String value,
    int? valueWithoutFormat, {
    bool isTotal = false,
    Color? valueColor,
  }) {
    if (valueWithoutFormat == null || valueWithoutFormat <= 0.00) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: Helper(context).textTheme.bodyMedium?.copyWith(
                  fontSize: isTotal ? 15 : 13,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
                  color: isTotal ? Colors.black : greyDark,
                ),
          ),
        ),
        Text(
          value,
          style: Helper(context).textTheme.bodyLarge?.copyWith(
                color: valueColor ?? Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: isTotal ? 19 : 14,
              ),
        ),
      ],
    );
  }
}
