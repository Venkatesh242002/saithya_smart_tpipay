import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:lekra/controllers/order_controlller.dart';
import 'package:lekra/data/models/product_model.dart';
import 'package:lekra/services/constants.dart';
import 'package:lekra/services/date_formatters_and_converters.dart';
import 'package:lekra/services/theme.dart';
import 'package:lekra/views/base/custom_image.dart';
import 'package:lekra/views/screens/order_screem/screen/order_details_screen.dart';
import 'package:lekra/views/screens/product_details_screen/product_details_screen.dart';

class OrderProductSection extends StatelessWidget {
  const OrderProductSection({
    super.key,
    required this.widget,
  });

  final OrderDetailsScreen widget;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(
      builder: (controller) {
        final order = controller.selectOrder ?? widget.orderModel;

        final List<ProductModel> products = order.products?.isNotEmpty == true
            ? order.products!
            : [widget.productModel];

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
                'Products (${products.length})',
                style: Helper(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
              ),
              const SizedBox(height: 16),
              ...products.map(
                (product) => _buildProductItem(
                  context,
                  product,
                  controller.isLoading,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProductItem(
    BuildContext context,
    ProductModel product,
    bool isLoading,
  ) {
    final imageUrl = product.images?.isNotEmpty == true
        ? product.images!.first.url ?? ''
        : '';

    final productJson = product.toJson();

    final price = product.discountedPrice ??
        productJson['price'] ??
        productJson['discounted_price'] ??
        0;

    return GestureDetector(
      onTap: () {
        if (isLoading) {
          showToast(
            message: 'Please wait...',
            toastType: ToastType.info,
          );
          return;
        }

        navigate(
          context: context,
          page: ProductDetailsScreen(
            productId: product.id,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomImage(
              path: imageUrl,
              height: 95,
              width: 95,
              fit: BoxFit.cover,
              radius: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    capitalize(product.name ?? ''),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Helper(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    PriceConverter.convertToNumberFormat(price),
                    style: Helper(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                          fontSize: 15,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Quantity: ${product.quantity ?? 1}',
                    style: Helper(context).textTheme.bodyMedium?.copyWith(
                          color: greyDark,
                          fontSize: 12,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Order ID: #${product.orderId ?? '-'}',
                    style: Helper(context).textTheme.bodySmall?.copyWith(
                          color: greyDark,
                          fontSize: 11,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
