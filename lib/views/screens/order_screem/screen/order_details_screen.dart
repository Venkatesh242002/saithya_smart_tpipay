import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:lekra/controllers/basic_controller.dart';
import 'package:lekra/controllers/order_controlller.dart';
import 'package:lekra/data/models/order_model.dart';
import 'package:lekra/data/models/product_model.dart';
import 'package:lekra/services/constants.dart';
import 'package:lekra/services/theme.dart';

import 'package:lekra/views/screens/order_screem/components/order_billing_infor_section.dart';
import 'package:lekra/views/screens/order_screem/components/order_booking_price_container.dart';
import 'package:lekra/views/screens/order_screem/components/order_product_section.dart';
import 'package:lekra/views/screens/order_screem/components/order_bill_action_button.dart';
import 'package:lekra/views/screens/order_screem/components/order_status_button.dart';
import 'package:lekra/views/screens/order_screem/screen/order_status_widget.dart';
import 'package:lekra/views/screens/widget/custom_appbar/custom_appbar2.dart';

class OrderDetailsScreen extends StatefulWidget {
  final ProductModel productModel;
  final OrderModel orderModel;

  const OrderDetailsScreen({
    super.key,
    required this.productModel,
    required this.orderModel,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orderController = Get.find<OrderController>();
      orderController.fetchOrderDetails().then((value) {
        log("address ------- ${widget.orderModel.addressId}");
        Get.find<BasicController>().fetchAddressId(
            addressId: orderController.selectOrder?.addressId ?? 0);
      });

      final addressId = widget.orderModel.addressId;

      if (addressId != null) {
        GetBuilder<BasicController>(
          builder: (basicController) {
            return OrderBillActionButton(
              order: widget.orderModel,
              address: basicController.orderAddress?.fullAddress,
            );
          },
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar2(
        title: "Order Details",
      ),
      body: SingleChildScrollView(
        padding: AppConstants.screenPadding,
        child: GetBuilder<OrderController>(
          builder: (orderController) {
            final OrderModel order =
                orderController.selectOrder ?? widget.orderModel;

            final address =
                Get.find<BasicController>().orderAddress?.fullAddress;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Order tracking
                OrderStatusWidget(
                  widget: widget,
                ),

                // Order price summary
                OrderBookingPriceDetailsContainer(
                  widget: widget,
                ),

                const SizedBox(height: 12),

                // Download bill
                OrderBillActionButton(
                  order: order,
                  address: address,
                ),

                const SizedBox(height: 14),

                // Payment information
                Container(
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
                      Text(
                        "Payment Information",
                        style: Helper(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                      ),
                      const SizedBox(height: 12),
                      BuildBillingRow(
                        label: "Payment Method:",
                        value: order.paymentMethod ?? "-",
                        color: greyDark,
                      ),
                      BuildBillingRow(
                        label: "Payment Status:",
                        value: order.paymentStatus?.toUpperCase() ?? "-",
                        color: order.paymentStatus?.toLowerCase() == "paid"
                            ? Colors.green
                            : greyDark,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // All order products
                OrderProductSection(
                  widget: widget,
                ),

                const SizedBox(height: 14),

                // Customer billing information
                OrderBillingInforSection(
                  order: order,
                ),

                const SizedBox(height: 20),
              ],
            );
          },
        ),
      ),
    );
  }
}
