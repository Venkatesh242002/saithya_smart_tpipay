import 'package:lekra/data/models/product_model.dart';
import 'package:lekra/services/constants.dart';

class OrderModel {
  final int? id;
  final String? orderNumber;
  final int? addressId;

  final int? subtotal;
  final int? discount;
  final int? coinsUsed;
  final int? coinDiscount;
  final int? cashbackUsed;
  final int? totalPrice;

  final double? commissionAmount;

  final DateTime? vendorCreditedAt;
  final DateTime? cashbackRefundedAt;
  final DateTime? coinsRefundedAt;

  final dynamic couponId;

  final String? paymentMethod;
  final String? paymentStatus;

  final String? orderStatus;
  final String? status;
  final String? statusLabel;

  final String? deliveryType;
  final String? deliveryTypeLabel;

  final int? deliveryCharge;
  final double? distanceKm;

  final String? deliveryOtp;
  final String? courierName;
  final String? trackingNumber;

  final double? liveLat;
  final double? liveLng;

  final dynamic cancellationReason;

  final String? billingName;
  final String? billingPhone;
  final String? billingEmail;

  final String? qrData;
  final int? qty;
  final String? dateTime;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  final List<ProductModel>? products;
  final DeliveryTracking? deliveryTracking;

  OrderModel({
    this.id,
    this.orderNumber,
    this.addressId,
    this.subtotal,
    this.discount,
    this.coinsUsed,
    this.coinDiscount,
    this.cashbackUsed,
    this.totalPrice,
    this.commissionAmount,
    this.vendorCreditedAt,
    this.cashbackRefundedAt,
    this.coinsRefundedAt,
    this.couponId,
    this.paymentMethod,
    this.paymentStatus,
    this.orderStatus,
    this.status,
    this.statusLabel,
    this.deliveryType,
    this.deliveryTypeLabel,
    this.deliveryCharge,
    this.distanceKm,
    this.deliveryOtp,
    this.courierName,
    this.trackingNumber,
    this.liveLat,
    this.liveLng,
    this.cancellationReason,
    this.billingName,
    this.billingPhone,
    this.billingEmail,
    this.qrData,
    this.qty,
    this.dateTime,
    this.createdAt,
    this.updatedAt,
    this.products,
    this.deliveryTracking,
  });

  // ---------------- PARSING HELPERS ----------------

  static int? _parseInt(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;

    if (value is num) return value.toInt();

    return num.tryParse(value.toString())?.toInt();
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;

    if (value is num) return value.toDouble();

    return double.tryParse(value.toString());
  }

  static String? _parseString(dynamic value) {
    return value?.toString();
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;

    return DateTime.tryParse(value.toString());
  }

  static bool? _parseBool(dynamic value) {
    if (value == null) return null;

    if (value is bool) return value;

    if (value is num) return value != 0;

    final stringValue = value.toString().toLowerCase();

    if (stringValue == 'true' || stringValue == '1') {
      return true;
    }

    if (stringValue == 'false' || stringValue == '0') {
      return false;
    }

    return null;
  }

  // ---------------- FROM JSON ----------------

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final parentId = _parseInt(json["id"]);

    final parentStatus = _parseString(json["status"] ?? json["order_status"]);

    final parentCreatedAt = _parseString(json["created_at"]);

    final productList = json["products"];

    final trackingData = json["delivery_tracking"];

    return OrderModel(
      id: parentId,

      orderNumber: _parseString(json["order_number"]),
      addressId: _parseInt(json["address_id"]),

      subtotal: _parseInt(json["subtotal"]),
      discount: _parseInt(json["discount"]),
      coinsUsed: _parseInt(json["coins_used"]),
      coinDiscount: _parseInt(json["coin_discount"]),
      cashbackUsed: _parseInt(json["cashback_used"]),
      totalPrice: _parseInt(json["total_price"]),

      commissionAmount: _parseDouble(json["commission_amount"]),

      vendorCreditedAt: _parseDateTime(json["vendor_credited_at"]),
      cashbackRefundedAt: _parseDateTime(json["cashback_refunded_at"]),
      coinsRefundedAt: _parseDateTime(json["coins_refunded_at"]),

      couponId: json["coupon_id"],

      paymentMethod: _parseString(json["payment_method"]),
      paymentStatus: _parseString(json["payment_status"]),

      orderStatus: _parseString(json["order_status"]),
      status: parentStatus,
      statusLabel: _parseString(json["status_label"]),

      deliveryType: _parseString(json["delivery_type"]),
      deliveryTypeLabel: _parseString(json["delivery_type_label"]),

      deliveryCharge: _parseInt(json["delivery_charge"]),
      distanceKm: _parseDouble(json["distance_km"]),

      deliveryOtp: _parseString(json["delivery_otp"]),
      courierName: _parseString(json["courier_name"]),
      trackingNumber: _parseString(json["tracking_number"]),

      liveLat: _parseDouble(json["live_lat"]),
      liveLng: _parseDouble(json["live_lng"]),

      cancellationReason: json["cancellation_reason"],

      billingName: _parseString(json["billing_name"]),
      billingPhone: _parseString(json["billing_phone"]),
      billingEmail: _parseString(json["billing_email"]),

      qrData: _parseString(json["qr_data"]),
      qty: _parseInt(json["qty"]),
      dateTime: _parseString(json["date_time"]),

      createdAt: _parseDateTime(json["created_at"]),
      updatedAt: _parseDateTime(json["updated_at"]),

      // Product list
      products: productList is List
          ? productList.map<ProductModel>((item) {
              final productMap = Map<String, dynamic>.from(item as Map);

              productMap.putIfAbsent("order_id", () => parentId);
              productMap.putIfAbsent("status", () => parentStatus);
              productMap.putIfAbsent("created_at", () => parentCreatedAt);

              return ProductModel.fromJson(productMap);
            }).toList()
          : <ProductModel>[],

      // Delivery tracking
      deliveryTracking: trackingData is Map
          ? DeliveryTracking.fromJson(
              Map<String, dynamic>.from(trackingData),
            )
          : null,
    );
  }

  // ---------------- TO JSON ----------------

  Map<String, dynamic> toJson() => {
        "id": id,
        "order_number": orderNumber,
        "address_id": addressId,
        "subtotal": subtotal,
        "discount": discount,
        "coins_used": coinsUsed,
        "coin_discount": coinDiscount,
        "cashback_used": cashbackUsed,
        "total_price": totalPrice,
        "commission_amount": commissionAmount,
        "vendor_credited_at": vendorCreditedAt?.toIso8601String(),
        "cashback_refunded_at": cashbackRefundedAt?.toIso8601String(),
        "coins_refunded_at": coinsRefundedAt?.toIso8601String(),
        "coupon_id": couponId,
        "payment_method": paymentMethod,
        "payment_status": paymentStatus,
        "order_status": orderStatus,
        "status": status,
        "status_label": statusLabel,
        "delivery_type": deliveryType,
        "delivery_type_label": deliveryTypeLabel,
        "delivery_charge": deliveryCharge,
        "distance_km": distanceKm,
        "delivery_otp": deliveryOtp,
        "courier_name": courierName,
        "tracking_number": trackingNumber,
        "live_lat": liveLat,
        "live_lng": liveLng,
        "cancellation_reason": cancellationReason,
        "billing_name": billingName,
        "billing_phone": billingPhone,
        "billing_email": billingEmail,
        "qr_data": qrData,
        "qty": qty,
        "date_time": dateTime,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "products": products?.map((x) => x.toJson()).toList() ?? [],
        "delivery_tracking": deliveryTracking?.toJson(),
      };

// Add inside OrderModel

  String get subtotalFormat =>
      PriceConverter.convertToNumberFormat(subtotal ?? 0);

  String get discountFormat =>
      PriceConverter.convertToNumberFormat(discount ?? 0);

  String get totalPriceFormat =>
      PriceConverter.convertToNumberFormat(totalPrice ?? 0);

  String get commissionAmountFormat =>
      PriceConverter.convertToNumberFormat(commissionAmount ?? 0);

  String get deliveryChargeFormat =>
      PriceConverter.convertToNumberFormat(deliveryCharge ?? 0);

  String get coinDiscountFormat =>
      PriceConverter.convertToNumberFormat(coinDiscount ?? 0);

  String get cashbackUsedFormat =>
      PriceConverter.convertToNumberFormat(cashbackUsed ?? 0);
}

// =====================================================
// DELIVERY TRACKING MODEL
// =====================================================

class DeliveryTracking {
  final String? orderStatus;
  final String? status;
  final String? statusLabel;

  final String? deliveryType;
  final String? deliveryTypeLabel;
  final String? deliveryArrangement;

  final String? courierName;
  final String? trackingNumber;
  final String? awbNumber;

  final double? liveLat;
  final double? liveLng;

  final bool? hasLiveLocation;

  final String? estimatedDeliveryTime;

  final int? deliveryCharge;
  final String? deliveryOtp;

  final double? distanceKm;

  final dynamic shippingLabelUrl;
  final dynamic cancellationReason;

  DeliveryTracking({
    this.orderStatus,
    this.status,
    this.statusLabel,
    this.deliveryType,
    this.deliveryTypeLabel,
    this.deliveryArrangement,
    this.courierName,
    this.trackingNumber,
    this.awbNumber,
    this.liveLat,
    this.liveLng,
    this.hasLiveLocation,
    this.estimatedDeliveryTime,
    this.deliveryCharge,
    this.deliveryOtp,
    this.distanceKm,
    this.shippingLabelUrl,
    this.cancellationReason,
  });

  factory DeliveryTracking.fromJson(Map<String, dynamic> json) {
    return DeliveryTracking(
      orderStatus: OrderModel._parseString(json["order_status"]),
      status: OrderModel._parseString(json["status"]),
      statusLabel: OrderModel._parseString(json["status_label"]),
      deliveryType: OrderModel._parseString(json["delivery_type"]),
      deliveryTypeLabel: OrderModel._parseString(json["delivery_type_label"]),
      deliveryArrangement:
          OrderModel._parseString(json["delivery_arrangement"]),
      courierName: OrderModel._parseString(json["courier_name"]),
      trackingNumber: OrderModel._parseString(json["tracking_number"]),
      awbNumber: OrderModel._parseString(json["awb_number"]),
      liveLat: OrderModel._parseDouble(json["live_lat"]),
      liveLng: OrderModel._parseDouble(json["live_lng"]),
      hasLiveLocation: OrderModel._parseBool(json["has_live_location"]),
      estimatedDeliveryTime:
          OrderModel._parseString(json["estimated_delivery_time"]),
      deliveryCharge: OrderModel._parseInt(json["delivery_charge"]),
      deliveryOtp: OrderModel._parseString(json["delivery_otp"]),
      distanceKm: OrderModel._parseDouble(json["distance_km"]),
      shippingLabelUrl: json["shipping_label_url"],
      cancellationReason: json["cancellation_reason"],
    );
  }

  Map<String, dynamic> toJson() => {
        "order_status": orderStatus,
        "status": status,
        "status_label": statusLabel,
        "delivery_type": deliveryType,
        "delivery_type_label": deliveryTypeLabel,
        "delivery_arrangement": deliveryArrangement,
        "courier_name": courierName,
        "tracking_number": trackingNumber,
        "awb_number": awbNumber,
        "live_lat": liveLat,
        "live_lng": liveLng,
        "has_live_location": hasLiveLocation,
        "estimated_delivery_time": estimatedDeliveryTime,
        "delivery_charge": deliveryCharge,
        "delivery_otp": deliveryOtp,
        "distance_km": distanceKm,
        "shipping_label_url": shippingLabelUrl,
        "cancellation_reason": cancellationReason,
      };
}
