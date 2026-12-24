import 'package:flutter/material.dart';
import 'package:lekra/data/models/order_model.dart';
import 'package:lekra/services/order_bill_pdf_service.dart';
import 'package:printing/printing.dart';

class OrderBillPreviewScreen extends StatelessWidget {
  final OrderModel order;
  final String? address;

  const OrderBillPreviewScreen({
    super.key,
    required this.order,
    this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Order Bill',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: PdfPreview(
        build: (format) {
          return OrderBillPdfService.generatePdf(
            order,
            address: address,
          );
        },
        allowPrinting: false,
        allowSharing: false,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        pdfFileName: 'Order_Bill_${order.orderNumber ?? order.id}.pdf',
      ),
    );
  }
}
