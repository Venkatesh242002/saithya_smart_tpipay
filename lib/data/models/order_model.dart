import 'package:lekra/data/models/body/address_model.dart';
import 'package:lekra/data/models/product_model.dart';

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

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final parentId = _parseInt(json["id"]);
    final parentStatus = (json["status"] ?? json["order_status"])?.toString();
    final parentCreatedAt = json["created_at"]?.toString();

    return OrderModel(
      id: parentId,
      orderNumber: json["order_number"]?.toString(),
      addressId: _parseInt(json["address_id"]),
      subtotal: _parseInt(json["subtotal"]),
      discount: _parseInt(json["discount"]),
      coinsUsed: _parseInt(json["coins_used"]),
      coinDiscount: _parseInt(json["coin_discount"]),
      cashbackUsed: _parseInt(json["cashback_used"]),
      totalPrice: _parseInt(json["total_price"]),
      couponId: json["coupon_id"],
      paymentMethod: json["payment_method"]?.toString(),
      paymentStatus: json["payment_status"]?.toString(),
      orderStatus: json["order_status"]?.toString(),
      status: parentStatus,
      statusLabel: json["status_label"]?.toString(),
      deliveryType: json["delivery_type"]?.toString(),
      deliveryTypeLabel: json["delivery_type_label"]?.toString(),
      deliveryCharge: _parseInt(json["delivery_charge"]),
      distanceKm: _parseDouble(json["distance_km"]),
      deliveryOtp: json["delivery_otp"]?.toString(),
      courierName: json["courier_name"]?.toString(),
      trackingNumber: json["tracking_number"]?.toString(),
      cancellationReason: json["cancellation_reason"],
      billingName: json["billing_name"]?.toString(),
      billingPhone: json["billing_phone"]?.toString(),
      billingEmail: json["billing_email"]?.toString(),
      qrData: json["qr_data"]?.toString(),
      qty: _parseInt(json["qty"]),
      dateTime: json["date_time"]?.toString(),
      createdAt:
          parentCreatedAt == null ? null : DateTime.tryParse(parentCreatedAt),
      updatedAt: json["updated_at"] == null
          ? null
          : DateTime.tryParse(json["updated_at"].toString()),
      products: json["products"] == null
          ? []
          : (json["products"] as List).map((x) {
              final productMap = Map<String, dynamic>.from(x as Map);
              productMap.putIfAbsent("order_id", () => parentId);
              productMap.putIfAbsent("status", () => parentStatus);
              productMap.putIfAbsent("created_at", () => parentCreatedAt);
              return ProductModel.fromJson(productMap);
            }).toList(),
      deliveryTracking: json["delivery_tracking"] == null
          ? null
          : DeliveryTracking.fromJson(
              Map<String, dynamic>.from(json["delivery_tracking"]),
            ),
    );
  }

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
        "cancellation_reason": cancellationReason,
        "billing_name": billingName,
        "billing_phone": billingPhone,
        "billing_email": billingEmail,
        "qr_data": qrData,
        "qty": qty,
        "date_time": dateTime,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "products": products == null
            ? []
            : List<dynamic>.from(products!.map((x) => x.toJson())),
        "delivery_tracking": deliveryTracking?.toJson(),
      };
}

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

  factory DeliveryTracking.fromJson(Map<String, dynamic> json) =>
      DeliveryTracking(
        orderStatus: json["order_status"]?.toString(),
        status: json["status"]?.toString(),
        statusLabel: json["status_label"]?.toString(),
        deliveryType: json["delivery_type"]?.toString(),
        deliveryTypeLabel: json["delivery_type_label"]?.toString(),
        deliveryArrangement: json["delivery_arrangement"]?.toString(),
        courierName: json["courier_name"]?.toString(),
        trackingNumber: json["tracking_number"]?.toString(),
        awbNumber: json["awb_number"]?.toString(),
        liveLat: OrderModel._parseDouble(json["live_lat"]),
        liveLng: OrderModel._parseDouble(json["live_lng"]),
        hasLiveLocation: json["has_live_location"],
        estimatedDeliveryTime: json["estimated_delivery_time"]?.toString(),
        deliveryCharge: OrderModel._parseInt(json["delivery_charge"]),
        deliveryOtp: json["delivery_otp"]?.toString(),
        distanceKm: OrderModel._parseDouble(json["distance_km"]),
        shippingLabelUrl: json["shipping_label_url"],
        cancellationReason: json["cancellation_reason"],
      );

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
