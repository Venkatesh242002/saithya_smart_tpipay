import 'package:lekra/data/models/product_model.dart';
import 'package:lekra/services/constants.dart';

class CardModel {
  List<ProductModel>? products;
  int? cartId;
  String? subtotal;
  String? productDiscount;
  String? totalPrice;
  final String? couponType;
  final String? couponValue;
  final String? couponDiscount;
  final String? couponCode;

  final int? rewardPointsUsed;
  final int? rewardPointsBalance;
  final String? rewardDiscount;
  final String? membershipDiscount;
  final dynamic membershipPlan;
  final bool? useCoins;
  final bool? canUseCoins;
  final int? availableCoins;
  final int? coinsUsed;
  final String? coinDiscount;
  final int? maxCoinsAllowed;
  final String? maxCoinDiscount;
  final int? remainingCoins;
  final int? coinRate;
  final String? coinRateLabel;
  final int? coinMaxPercent;
  final bool? useCashback;
  final bool? canUseCashback;
  final String? cashbackBalance;
  final double? availableCashback;
  final String? cashbackUsed;
  final String? cashbackDiscount;

  CardModel({
    this.products,
    this.cartId,
    this.subtotal,
    this.productDiscount,
    this.totalPrice,
    this.couponDiscount,
    this.couponCode,
    this.couponType,
    this.couponValue,
    this.rewardPointsUsed,
    this.rewardPointsBalance,
    this.rewardDiscount,
    this.membershipDiscount,
    this.membershipPlan,
    this.useCoins,
    this.canUseCoins,
    this.availableCoins,
    this.coinsUsed,
    this.coinDiscount,
    this.maxCoinsAllowed,
    this.maxCoinDiscount,
    this.remainingCoins,
    this.coinRate,
    this.coinRateLabel,
    this.coinMaxPercent,
    this.useCashback,
    this.canUseCashback,
    this.cashbackBalance,
    this.availableCashback,
    this.cashbackUsed,
    this.cashbackDiscount,
  });

  factory CardModel.fromJson(Map<String, dynamic> json) {
    var rawProducts = json["products"] ?? json["items"];
    List<ProductModel> productList = [];
    if (rawProducts is List) {
      productList = rawProducts
          .map((x) => ProductModel.fromJson(Map<String, dynamic>.from(x)))
          .toList();
    }

    return CardModel(
      cartId: json["cart_id"] is int
          ? json["cart_id"]
          : int.tryParse(json["cart_id"]?.toString() ?? '1'),
      products: productList,
      subtotal: json["subtotal"]?.toString(),
      productDiscount: json["product_discount"]?.toString() ?? "0.00",
      totalPrice:
          json["total_price"]?.toString() ?? json["subtotal"]?.toString(),
      couponType: json["coupon_type"]?.toString(),
      couponValue: json["coupon_value"]?.toString(),
      couponDiscount: json["coupon_discount"]?.toString(),
      couponCode: json["coupon_code"],
      rewardPointsUsed: json["reward_points_used"] is int
          ? json["reward_points_used"]
          : int.tryParse(json["reward_points_used"]?.toString() ?? "0"),
      rewardPointsBalance: int.tryParse(
        json["reward_points_balance"]?.toString() ?? "0",
      ),
      rewardDiscount: json["reward_discount"]?.toString(),
      membershipDiscount: json["membership_discount"],
      membershipPlan: json["membership_plan"],
      useCoins: json["use_coins"],
      canUseCoins: json["can_use_coins"],
      availableCoins: json["available_coins"],
      coinsUsed: json["coins_used"],
      coinDiscount: json["coin_discount"],
      maxCoinsAllowed: json["max_coins_allowed"],
      maxCoinDiscount: json["max_coin_discount"],
      remainingCoins: json["remaining_coins"],
      coinRate: json["coin_rate"],
      coinRateLabel: json["coin_rate_label"],
      coinMaxPercent: json["coin_max_percent"],
      useCashback: json["use_cashback"],
      canUseCashback: json["can_use_cashback"],
      cashbackBalance: json["cashback_balance"],
      availableCashback: json["available_cashback"]?.toDouble(),
      cashbackUsed: json["cashback_used"],
      cashbackDiscount: json["cashback_discount"],
    );
  }

  Map<String, dynamic> toJson() => {
        "cart_id": cartId,
        "products": products == null
            ? []
            : List<dynamic>.from(products!.map((x) => x.toJson())),
        "subtotal": subtotal,
        "product_discount": productDiscount,
        "total_price": totalPrice,
        "coupon_discount": couponDiscount,
        "coupon_code": couponCode,
        "coupon_type": couponType,
        "coupon_value": couponValue,
        "reward_points_used": rewardPointsUsed,
        "reward_points_balance": rewardPointsBalance,
        "reward_discount": rewardDiscount,
        "membership_discount": membershipDiscount,
        "membership_plan": membershipPlan,
        "use_coins": useCoins,
        "can_use_coins": canUseCoins,
        "available_coins": availableCoins,
        "coins_used": coinsUsed,
        "coin_discount": coinDiscount,
        "max_coins_allowed": maxCoinsAllowed,
        "max_coin_discount": maxCoinDiscount,
        "remaining_coins": remainingCoins,
        "coin_rate": coinRate,
        "coin_rate_label": coinRateLabel,
        "coin_max_percent": coinMaxPercent,
        "use_cashback": useCashback,
        "can_use_cashback": canUseCashback,
        "cashback_balance": cashbackBalance,
        "available_cashback": availableCashback,
        "cashback_used": cashbackUsed,
        "cashback_discount": cashbackDiscount,
      };

  String get totalPriceFormat => PriceConverter.convertToNumberFormat(
      double.tryParse(totalPrice ?? "0.00") ?? 0.0);

  String get discountFormat => PriceConverter.convertToNumberFormat(
      double.tryParse(productDiscount ?? "0.00") ?? 0.0);

  String get subtotalFormat => PriceConverter.convertToNumberFormat(
      double.tryParse(subtotal ?? "0.00") ?? 0.0);

  String get couponDiscountFormat => PriceConverter.convertToNumberFormat(
        double.tryParse(couponDiscount ?? "0.00") ?? 0.0,
      );
  String get rewardDiscountFormat => PriceConverter.convertToNumberFormat(
        double.tryParse(rewardDiscount ?? "0.00") ?? 0.0,
      );
  String get membershipDiscountFormat => PriceConverter.convertToNumberFormat(
        double.tryParse(membershipDiscount ?? "0.00") ?? 0.0,
      );
  String get coinDiscountFormat => PriceConverter.convertToNumberFormat(
        double.tryParse(coinDiscount ?? "0.00") ?? 0.0,
      );
  String get cashbackDiscountFormat => PriceConverter.convertToNumberFormat(
        double.tryParse(cashbackDiscount ?? "0.00") ?? 0.0,
      );
  String get availableCashbackFormat => PriceConverter.convertToNumberFormat(
        availableCashback ?? 0.0,
      );
}
