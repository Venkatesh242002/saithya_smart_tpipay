import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:lekra/data/models/order_model.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class OrderBillPdfService {
  static final NumberFormat _currencyFormat =
      NumberFormat('#,##,##0.00', 'en_IN');

  static double _number(dynamic value) {
    if (value == null) return 0;

    if (value is num) return value.toDouble();

    return double.tryParse(
          value.toString().replaceAll(',', '').trim(),
        ) ??
        0;
  }

  static dynamic _firstValue(
    Map<String, dynamic> data,
    List<String> keys,
  ) {
    for (final key in keys) {
      if (data[key] != null) return data[key];
    }
    return null;
  }

  static String _money(dynamic value) {
    return 'INR ${_currencyFormat.format(_number(value))}';
  }

  static String _date(OrderModel order) {
    if (order.createdAt != null) {
      return DateFormat('dd MMM yyyy, hh:mm a')
          .format(order.createdAt!.toLocal());
    }

    return order.dateTime ?? '-';
  }

  static Future<Uint8List> generatePdf(
    OrderModel order, {
    String? address,
  }) async {
    final pdf = pw.Document();

    final products = order.products ?? [];

    final items = products.map((product) {
      final data = Map<String, dynamic>.from(product.toJson());

      final name = _firstValue(data, [
            'name',
            'product_name',
            'title',
          ])?.toString() ??
          'Product';

      final price = _number(
        _firstValue(data, [
          'price',
          'discounted_price',
          'discountedPrice',
          'selling_price',
          'unit_price',
        ]),
      );

      final quantity = _number(
        _firstValue(data, ['quantity', 'qty']),
      ).toInt();

      return _BillItem(
        name: name,
        price: price,
        quantity: quantity > 0 ? quantity : 1,
      );
    }).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'ORDER BILL',
                      style: pw.TextStyle(
                        fontSize: 25,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blueGrey900,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'Purchase receipt',
                      style: const pw.TextStyle(
                        fontSize: 11,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.green50,
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Text(
                    (order.paymentStatus ?? 'Unpaid').toUpperCase(),
                    style: pw.TextStyle(
                      color: PdfColors.green800,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 22),
            pw.Divider(color: PdfColors.grey400),

            // Order information
            pw.SizedBox(height: 12),
            pw.Text(
              'ORDER INFORMATION',
              style: _headingStyle,
            ),
            pw.SizedBox(height: 10),

            _infoRow('Order Number', order.orderNumber ?? '-'),
            _infoRow('Order Date', _date(order)),
            _infoRow(
              'Order Status',
              order.statusLabel ?? order.status ?? order.orderStatus ?? '-',
            ),
            _infoRow(
              'Payment Method',
              order.paymentMethod ?? '-',
            ),
            _infoRow(
              'Payment Status',
              order.paymentStatus ?? '-',
            ),
            _infoRow(
              'Delivery Type',
              order.deliveryTypeLabel ?? '-',
            ),
            _infoRow(
              'Coins Used',
              '${order.coinsUsed ?? 0}',
            ),

            pw.SizedBox(height: 20),
            pw.Divider(color: PdfColors.grey400),

            // Billing information
            pw.SizedBox(height: 12),
            pw.Text(
              'BILLING INFORMATION',
              style: _headingStyle,
            ),
            pw.SizedBox(height: 10),

            _infoRow('Name', order.billingName ?? '-'),
            _infoRow('Phone', order.billingPhone ?? '-'),
            _infoRow('Email', order.billingEmail ?? '-'),
            _infoRow(
              'Address',
              (address != null && address.trim().isNotEmpty)
                  ? address
                  : 'Address ID: ${order.addressId ?? '-'}',
            ),

            pw.SizedBox(height: 22),

            // Product details
            pw.Text(
              'PRODUCT DETAILS',
              style: _headingStyle,
            ),
            pw.SizedBox(height: 10),

            if (items.isNotEmpty)
              pw.Table(
                border: pw.TableBorder.all(
                  color: PdfColors.grey300,
                  width: 0.6,
                ),
                columnWidths: {
                  0: const pw.FlexColumnWidth(4),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(2),
                  3: const pw.FlexColumnWidth(2),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.grey200,
                    ),
                    children: [
                      _tableCell('Product', bold: true),
                      _tableCell('Qty', bold: true),
                      _tableCell('Price', bold: true),
                      _tableCell('Total', bold: true),
                    ],
                  ),
                  ...items.map(
                    (item) => pw.TableRow(
                      children: [
                        _tableCell(item.name),
                        _tableCell('${item.quantity}'),
                        _tableCell(_money(item.price)),
                        _tableCell(
                          _money(item.price * item.quantity),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            else
              pw.Text(
                'No product details available.',
                style: const pw.TextStyle(fontSize: 11),
              ),

            pw.SizedBox(height: 22),

            // Price summary
            pw.Text(
              'PAYMENT SUMMARY',
              style: _headingStyle,
            ),
            pw.SizedBox(height: 10),

            _summaryRow('Subtotal', order.subtotal),
            _summaryRow('Discount', order.discount),
            _summaryRow('Coin Discount', order.coinDiscount),
            _summaryRow('Cashback Used', order.cashbackUsed),
            _summaryRow('Delivery Charge', order.deliveryCharge),

            pw.SizedBox(height: 8),
            pw.Divider(color: PdfColors.grey400),
            pw.SizedBox(height: 8),

            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'GRAND TOTAL',
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  _money(order.totalPrice),
                  style: pw.TextStyle(
                    fontSize: 17,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue800,
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 35),

            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                children: [
                  pw.Text(
                    'Thank you for your order!',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    'This is a computer-generated purchase receipt.',
                    textAlign: pw.TextAlign.center,
                    style: const pw.TextStyle(
                      fontSize: 9,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
            ),
          ];
        },
        footer: (context) {
          return pw.Container(
            alignment: pw.Alignment.center,
            margin: const pw.EdgeInsets.only(top: 15),
            child: pw.Text(
              'Order ${order.orderNumber ?? ''} | Page ${context.pageNumber} of ${context.pagesCount}',
              style: const pw.TextStyle(
                fontSize: 9,
                color: PdfColors.grey600,
              ),
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static const _headingStyle = pw.TextStyle(
    fontSize: 12,
    fontWeight: pw.FontWeight.bold,
    color: PdfColors.blueGrey900,
  );

  static pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 105,
            child: pw.Text(
              label,
              style: const pw.TextStyle(
                fontSize: 10,
                color: PdfColors.grey700,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _tableCell(
    String value, {
    bool bold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _summaryRow(String label, dynamic amount) {
    if (double.tryParse(amount.toString()) == null ||
        (double.tryParse(amount.toString()) ?? 0.0) <= 0.00) {
      return pw.SizedBox.shrink();
    }

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.Text(
            _money(amount),
            style: const pw.TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _BillItem {
  final String name;
  final double price;
  final int quantity;

  const _BillItem({
    required this.name,
    required this.price,
    required this.quantity,
  });
}
