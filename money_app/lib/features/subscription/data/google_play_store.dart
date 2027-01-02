import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart' show ReplacementMode;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../domain/plan_store.dart';

class GooglePlayStore implements PlanStore {
  final _products = <String, ProductDetails>{};

  // Chạm vào `instance` là nối dịch vụ thanh toán, nên chỉ gọi khi máy thật sự dùng tới.
  InAppPurchase get _play => InAppPurchase.instance;

  @override
  bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Stream<List<StoreReceipt>> get receipts =>
      _play.purchaseStream.map((purchases) => purchases.map(_toReceipt).toList());

  @override
  Future<Map<String, String>> prices(Set<String> productIds) async {
    if (!await _play.isAvailable()) return const {};

    final response = await _play.queryProductDetails(productIds);
    // Mỗi khuyến mãi về thành một dòng riêng cùng mã, với giá của kỳ khuyến mãi. Chỉ lấy dòng giá gốc để
    // số hiện ra đúng là số bị thu mỗi kỳ.
    for (final product in response.productDetails.where(_isBasePrice)) {
      _products[product.id] = product;
    }
    return {
      for (final id in productIds)
        if (_products[id] case final product?) id: product.price,
    };
  }

  @override
  Future<void> buy(String productId, {required String accountId, String? replacing}) async {
    final product = _products[productId];
    if (product == null) throw StateError('No price loaded for $productId');
    final opened = await _play.buyNonConsumable(
      purchaseParam: GooglePlayPurchaseParam(
        productDetails: product,
        applicationUserName: accountId,
        changeSubscriptionParam: replacing == null
            ? null
            : ChangeSubscriptionParam(
                oldPurchaseDetails: await _owned(replacing),
                // Gói năm rẻ hơn tính theo tháng nên Google không nhận chargeProratedPrice; kiểu mặc định thì chưa thu
                // tiền ngay, gói năm vừa đổi lại hiện hết hạn sau vài ngày.
                replacementMode: ReplacementMode.chargeFullPrice,
              ),
      ),
    );
    // Không mở được màn trả tiền thì cũng không có kết quả nào báo về.
    if (!opened) throw StateError('Google Play billing flow did not open');
  }

  Future<GooglePlayPurchaseDetails> _owned(String productId) async {
    final past = await _play
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (past.error case final error?) throw StateError('Could not read past purchases: ${error.message}');
    for (final purchase in past.pastPurchases) {
      if (purchase.productID == productId && purchase.status != PurchaseStatus.pending) return purchase;
    }
    throw PlanNotOwnedException();
  }

  @override
  Future<void> restore() => _play.restorePurchases();

  static bool _isBasePrice(ProductDetails product) {
    if (product is! GooglePlayProductDetails) return true;
    final index = product.subscriptionIndex;
    return index != null && product.productDetails.subscriptionOfferDetails?[index].offerId == null;
  }

  StoreReceipt _toReceipt(PurchaseDetails purchase) => StoreReceipt(
        switch (purchase.status) {
          PurchaseStatus.purchased || PurchaseStatus.restored => StoreReceiptStatus.paid,
          PurchaseStatus.pending => StoreReceiptStatus.pending,
          PurchaseStatus.canceled => StoreReceiptStatus.canceled,
          PurchaseStatus.error => (purchase.error?.message ?? '').contains('itemAlreadyOwned')
              ? StoreReceiptStatus.alreadyOwned
              : StoreReceiptStatus.failed,
        },
        token: purchase.verificationData.serverVerificationData,
        complete: () => _play.completePurchase(purchase),
      );
}
