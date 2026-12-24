import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekra/controllers/order_controlller.dart';
import 'package:lekra/data/models/order_model.dart';
import 'package:lekra/services/constants.dart';
import 'package:lekra/services/theme.dart';
import 'package:lekra/views/screens/order_screem/screen/order_details_screen.dart';

enum OrderTimelineStatus {
  pending,
  accepted,
  preparing,
  outForDelivery,
  delivered,
  completed,
  rejected,
  cancelled,
}

class OrderStatusWidget extends StatelessWidget {
  final OrderDetailsScreen widget;

  const OrderStatusWidget({
    super.key,
    required this.widget,
  });

  OrderTimelineStatus _resolveStatus(OrderModel order) {
    final raw =
        (order.status ?? order.orderStatus ?? order.statusLabel ?? 'pending')
            .toLowerCase()
            .trim()
            .replaceAll(RegExp(r'[\s&-]+'), '_');

    if (raw.contains('reject')) {
      return OrderTimelineStatus.rejected;
    }

    if (raw.contains('cancel')) {
      return OrderTimelineStatus.cancelled;
    }

    if (raw == 'completed') {
      return OrderTimelineStatus.completed;
    }

    if (raw.contains('deliver') && !raw.contains('out_')) {
      return OrderTimelineStatus.delivered;
    }

    if (raw.contains('out_for_delivery') ||
        raw.contains('out_for_local_delivery')) {
      return OrderTimelineStatus.outForDelivery;
    }

    if (raw.contains('process') ||
        raw.contains('prepar') ||
        raw.contains('pack')) {
      return OrderTimelineStatus.preparing;
    }

    if (raw.contains('accept') || raw == 'confirmed') {
      return OrderTimelineStatus.accepted;
    }

    return OrderTimelineStatus.pending;
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(
      builder: (controller) {
        final order = controller.selectOrder ?? widget.orderModel;
        final status = _resolveStatus(order);

        final isRejected = status == OrderTimelineStatus.rejected;
        final isCancelled = status == OrderTimelineStatus.cancelled;
        final isTerminal = isRejected || isCancelled;

        final currentStep = switch (status) {
          OrderTimelineStatus.pending => 1,
          OrderTimelineStatus.accepted => 2,
          OrderTimelineStatus.preparing => 3,
          OrderTimelineStatus.outForDelivery => 4,
          OrderTimelineStatus.delivered || OrderTimelineStatus.completed => 5,
          _ => 0,
        };

        final title = isRejected
            ? 'REJECTED'
            : isCancelled
                ? 'CANCELLED'
                : status == OrderTimelineStatus.completed
                    ? 'COMPLETED'
                    : _steps[currentStep - 1].title.toUpperCase();

        final badgeColor = isRejected || isCancelled
            ? const Color(0xFFFEE2E2)
            : currentStep == 5
                ? const Color(0xFFDCFCE7)
                : const Color(0xFFEFF6FF);

        final textColor = isRejected || isCancelled
            ? const Color(0xFFB91C1C)
            : currentStep == 5
                ? const Color(0xFF15803D)
                : const Color(0xFF1D4ED8);

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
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
                children: [
                  Expanded(
                    child: Text(
                      'Order Tracking',
                      style: Helper(context).textTheme.titleLarge?.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (isTerminal)
                _buildTerminalMessage(
                  isRejected: isRejected,
                  reason: order.cancellationReason?.toString(),
                )
              else
                Column(
                  children: List.generate(
                    _steps.length,
                    (index) {
                      final step = index + 1;

                      return _buildStep(
                        context,
                        model: _steps[index],
                        isPassed: currentStep >= step,
                        isCurrent: currentStep == step,
                        isLast: index == _steps.length - 1,
                      );
                    },
                  ),
                ),
              if (status == OrderTimelineStatus.completed) ...[
                const SizedBox(height: 12),
                const Text(
                  'Your order has been successfully completed.',
                  style: TextStyle(
                    color: Color(0xFF15803D),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static const List<_OrderStep> _steps = [
    _OrderStep(
      title: 'Pending Acceptance',
      description: 'Waiting for the vendor to accept your order.',
      icon: Icons.schedule,
    ),
    _OrderStep(
      title: 'Accepted by Vendor',
      description: 'The vendor has accepted your order.',
      icon: Icons.verified_outlined,
    ),
    _OrderStep(
      title: 'Preparing & Packing Items',
      description: 'Your items are being prepared and packed.',
      icon: Icons.inventory_2_outlined,
    ),
    _OrderStep(
      title: 'Out for Local Delivery',
      description: 'Your order is on its way to your address.',
      icon: Icons.delivery_dining,
    ),
    _OrderStep(
      title: 'Delivered Successfully',
      description: 'Your order has been delivered successfully.',
      icon: Icons.check_circle_outline,
    ),
  ];

  Widget _buildStep(
    BuildContext context, {
    required _OrderStep model,
    required bool isPassed,
    required bool isCurrent,
    required bool isLast,
  }) {
    final activeColor = primaryColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isPassed ? activeColor : const Color(0xFFF1F5F9),
                border: isCurrent
                    ? Border.all(
                        color: activeColor.withValues(alpha: 0.3),
                        width: 3,
                      )
                    : null,
              ),
              child: Icon(
                isPassed ? Icons.check : model.icon,
                size: 15,
                color: isPassed ? Colors.white : Colors.grey,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 44,
                color: isPassed ? activeColor : const Color(0xFFE2E8F0),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  model.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isPassed ? FontWeight.bold : FontWeight.w500,
                    color: isPassed
                        ? const Color(0xFF0F172A)
                        : const Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  model.description,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isCurrent)
          Icon(
            Icons.radio_button_checked,
            size: 17,
            color: activeColor,
          ),
      ],
    );
  }

  Widget _buildTerminalMessage({
    required bool isRejected,
    String? reason,
  }) {
    final color =
        isRejected ? const Color(0xFFB91C1C) : const Color(0xFFB45309);

    final background =
        isRejected ? const Color(0xFFFEF2F2) : const Color(0xFFFFFBEB);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isRejected ? const Color(0xFFFECACA) : const Color(0xFFFDE68A),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isRejected ? Icons.block : Icons.cancel_outlined,
            color: color,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRejected ? 'Order Rejected' : 'Order Cancelled',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  reason != null && reason.isNotEmpty
                      ? 'Reason: $reason'
                      : isRejected
                          ? 'The vendor has rejected this order.'
                          : 'This order has been cancelled.',
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderStep {
  final String title;
  final String description;
  final IconData icon;

  const _OrderStep({
    required this.title,
    required this.description,
    required this.icon,
  });
}
