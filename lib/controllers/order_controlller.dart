import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekra/controllers/product_controller.dart';
import 'package:lekra/controllers/wallet_controller.dart';
import 'package:lekra/data/models/order_model.dart';
import 'package:lekra/data/models/product_model.dart';
import 'package:lekra/data/models/response/response_model.dart';
import 'package:lekra/data/repositories/order_repo.dart';

enum OrderStatus { all, pending, processing, completed, cancelled }

class OrderController extends GetxController implements GetxService {
  final OrderRepo orderRepo;
  OrderController({required this.orderRepo});
  bool isLoading = false;

  TextEditingController billingName = TextEditingController();
  TextEditingController billingEmail = TextEditingController();
  TextEditingController billingNumber = TextEditingController();

  int? orderId;
  Future<ResponseModel> postCheckout({
    required int? addressId,
    required String? code,
  }) async {
    log('----------- postCheckout Called ----------');

    ResponseModel responseModel;
    isLoading = true;
    update();
    // log("code : ${Get.find<CouponController>().couponCode}");

    try {
      Map<String, dynamic> data = {
        "address_id": addressId ?? "",
        "billing_name": billingName.text.trim(),
        "billing_email": billingEmail.text.trim(),
        "billing_phone": billingNumber.text.trim(),
        "code": code,
      };

      Response response = await orderRepo.postCheckout(data: FormData(data));

      if (response.statusCode == 200 && response.body['status'] == true) {
        orderId = response.body['order']['id'];
        log("Saved Order ID: $orderId");
        responseModel = ResponseModel(
            true, response.body['error'] ?? " postCheckout success");
      } else {
        responseModel = ResponseModel(
            false, response.body['error'] ?? "Error while postCheckout user");
      }
    } catch (e) {
      log('ERROR AT postCheckout(): $e');
      responseModel = ResponseModel(false, "Error while postCheckout user $e");
    }

    isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> postPayOrderWallet({
    required int? orderId,
  }) async {
    log('----------- postPayOrderWallet Called ----------');

    ResponseModel responseModel;
    isLoading = true;
    update();

    Map<String, dynamic> data = {
      "wallet_pin": Get.find<WalletController>().walletPin,
    };

    try {
      Response response = await orderRepo.postPayOrderWalled(
          orderId: orderId, data: FormData(data));

      if (response.statusCode == 200 && response.body['status'] == true) {
        responseModel = ResponseModel(
            true, response.body['message'] ?? " postPayOrderWallet success");

        Get.find<ProductController>().fetchCard();
      } else {
        responseModel = ResponseModel(false,
            response.body['error'] ?? "Error while postPayOrderWallet user");
      }
    } catch (e) {
      log('ERROR AT postPayOrderWallet(): $e');
      responseModel =
          ResponseModel(false, "Error while postPayOrderWallet user $e");
    }

    isLoading = false;
    update();
    return responseModel;
  }

  List<OrderModel> orderList = [];
  List<ProductModel> orderProductList = [];
  Future<ResponseModel> fetchOrder() async {
    log('----------- fetchOrder Called ----------');

    ResponseModel responseModel;
    isLoading = true;
    update();

    try {
      Response response = await orderRepo.fetchOrder();
      orderFilterList.clear();
      orderList.clear();
      orderProductList.clear();

      if (response.statusCode == 200 && response.body['status'] == true) {
        final List rawOrders = (response.body["data"] as List?) ?? [];

        orderList = rawOrders
            .map((order) =>
                OrderModel.fromJson(Map<String, dynamic>.from(order)))
            .toList();

        for (final order in orderList) {
          if (order.products != null) {
            orderProductList.addAll(order.products!);
          }
        }

        updateOrderStatus(selectedOrderStatus);

        responseModel = ResponseModel(
            true, response.body['message'] ?? "fetchOrder success");

        log("orderList length ${orderList.length}");
        log("product length ${orderProductList.length}");
      } else {
        responseModel = ResponseModel(
            false, response.body['error'] ?? "Error while fetchOrder user");
      }
    } catch (e) {
      log('ERROR AT fetchOrder(): $e');
      responseModel = ResponseModel(false, "Error while fetchOrder user $e");
    }

    isLoading = false;
    update();
    return responseModel;
  }

  OrderModel getOrderById(int? orderId) {
    return orderList.firstWhere(
      (order) => order.id == orderId,
      orElse: () => OrderModel(),
    );
  }

  OrderModel? selectOrder;

  void updateSelectOrder(int? orderId) {
    selectOrder = orderList.firstWhere(
      (orderModel) => orderModel.id?.toString() == orderId?.toString(),
      orElse: () => OrderModel(),
    );

    update();
  }

  OrderStatus selectedOrderStatus = OrderStatus.all;

  void updateOrderStatus(OrderStatus status) {
    selectedOrderStatus = status;

    if (status == OrderStatus.all) {
      orderFilterList = List.from(orderProductList);
    } else {
      orderFilterList = orderProductList.where((element) {
        return element.status.toString().toLowerCase() ==
            status.name.toLowerCase();
      }).toList();
    }

    log("Filtered items: ${orderFilterList.length}");
    update();
  }

  Future<ResponseModel> fetchOrderDetails() async {
    log('----------- fetchOrderDetails Called ----------');

    late ResponseModel responseModel;

    isLoading = true;
    update();

    try {
      final orderNumber = selectOrder?.orderNumber ?? '';

      if (orderNumber.isEmpty) {
        responseModel = ResponseModel(
          false,
          'Order number not found',
        );
      } else {
        final Response response = await orderRepo.fetchOrderDetails(
          orderId: orderNumber,
        );

        log('[fetchOrderDetails] Status: ${response.statusCode}');
        log('[fetchOrderDetails] Body: ${response.body}');

        final body = response.body;

        if (response.statusCode == 200 &&
            body is Map &&
            body['status'] == true) {
          final data = body['data'];

          if (data is Map) {
            // Convert API JSON into OrderModel
            selectOrder = OrderModel.fromJson(
              Map<String, dynamic>.from(data),
            );

            responseModel = ResponseModel(
              true,
              body['message']?.toString() ??
                  'Order details fetched successfully',
            );

            log('========== ORDER DETAILS SUCCESS ==========');
            log('Order ID: ${selectOrder?.id}');
            log('Order Number: ${selectOrder?.orderNumber}');
            log('Order Status: ${selectOrder?.status}');
            log('Payment Status: ${selectOrder?.paymentStatus}');
            log('Total Price: ${selectOrder?.totalPrice}');
            log('Products: ${selectOrder?.products?.length}');
            log('============================================');
          } else {
            responseModel = ResponseModel(
              false,
              'Invalid order details response',
            );
          }
        } else {
          responseModel = ResponseModel(
            false,
            body is Map
                ? (body['message'] ??
                        body['error'] ??
                        'Unable to fetch order details')
                    .toString()
                : 'Unable to fetch order details',
          );
        }
      }
    } catch (e, stackTrace) {
      log(
        'ERROR AT fetchOrderDetails(): $e',
        error: e,
        stackTrace: stackTrace,
      );

      responseModel = ResponseModel(
        false,
        'Error while fetching order details: $e',
      );
    } finally {
      isLoading = false;
      update();
    }

    return responseModel;
  }

  List<ProductModel> orderFilterList = [];

  bool userRewordCoinsState = false;

  void updateRewordCoinsState({required bool? value}) {
    userRewordCoinsState = value ?? false;
    update();
  }

  Future<ResponseModel> applyCashBackMoney() async {
    log('----------- applyCashBackMoney Called ----------');

    ResponseModel responseModel;
    isLoading = true;
    update();

    try {
      Map<String, dynamic> data = {
        "use_cashback": userRewordCoinsState,
        "coupon_code": "",
        "delivery_charge": 0
      };

      Response response =
          await orderRepo.applyCashBackMoney(data: FormData(data));

      if (response.statusCode == 200 && response.body['status'] == true) {
        responseModel = ResponseModel(
            true, response.body['message'] ?? " applyCashBackMoney success");
      } else {
        responseModel = ResponseModel(false,
            response.body['error'] ?? "Error while applyCashBackMoney user");
      }
    } catch (e) {
      log('ERROR AT applyCashBackMoney(): $e');
      responseModel =
          ResponseModel(false, "Error while applyCashBackMoney user $e");
    }

    isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> removeCashBackMoney() async {
    log('----------- removeCashBackMoney Called ----------');

    ResponseModel responseModel;
    isLoading = true;
    update();

    try {
      Map<String, dynamic> data = {
        "use_cashback": userRewordCoinsState,
      };

      Response response =
          await orderRepo.removeCashBackMoney(data: FormData(data));

      if (response.statusCode == 200 && response.body['status'] == true) {
        responseModel = ResponseModel(
            true, response.body['message'] ?? " removeCashBackMoney success");
      } else {
        responseModel = ResponseModel(false,
            response.body['error'] ?? "Error while removeCashBackMoney user");
      }
    } catch (e) {
      log('ERROR AT removeCashBackMoney(): $e');
      responseModel =
          ResponseModel(false, "Error while removeCashBackMoney user $e");
    }

    isLoading = false;
    update();
    return responseModel;
  }
}
