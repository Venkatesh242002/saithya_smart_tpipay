import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:lekra/controllers/basic_controller.dart';
import 'package:lekra/controllers/order_controlller.dart';
import 'package:lekra/data/models/order_model.dart';
import 'package:lekra/services/constants.dart';
import 'package:lekra/services/theme.dart';

class OrderBillingInforSection extends StatelessWidget {
  final OrderModel? order;

  const OrderBillingInforSection({
    super.key,
    this.order,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(
      builder: (controller) {
        final currentOrder = controller.selectOrder ?? order;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: greyBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Billing Information',
                style: Helper(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 14),
              BuildBillingRow(
                label: 'Name:',
                value: capitalize(currentOrder?.billingName ?? '-'),
                color: greyDark,
              ),
              BuildBillingRow(
                label: 'Phone:',
                value: currentOrder?.billingPhone == null
                    ? '-'
                    : '+91 ${currentOrder!.billingPhone}',
                color: greyDark,
              ),
              BuildBillingRow(
                label: 'Email:',
                value: currentOrder?.billingEmail ?? '-',
                color: greyDark,
              ),
              GetBuilder<BasicController>(
                builder: (basicController) {
                  final address = basicController.orderAddress?.fullAddress;

                  return BuildBillingRow(
                    label: 'Address:',
                    value: address != null && address.isNotEmpty
                        ? address
                        : 'Address ID: ${currentOrder?.addressId ?? '-'}',
                    color: greyDark,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class BuildBillingRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const BuildBillingRow({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: Helper(context).textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontSize: 13,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Helper(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
