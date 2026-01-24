import 'dart:async';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SubscriptionService extends ChangeNotifier {
  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;

  bool _available = false;
  String? selectedProductId;
  bool _isPremium = false;
  List<ProductDetails> _products = [];
  String? _currentSubscriptionId;
  DateTime? _subscriptionExpiry;

  bool get isPremium => _isPremium;
  List<ProductDetails> get products => _products;
  String? get currentSubscriptionId => _currentSubscriptionId;
  DateTime? get subscriptionExpiry => _subscriptionExpiry;

  SubscriptionService() {
    _init();
  }

  Future<void> _init() async {
    _available = await _iap.isAvailable();
    debugPrint('[Billing] In-app purchase available: $_available');

    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool('isPremium') ?? false;
    _currentSubscriptionId = prefs.getString('currentSubscriptionId');

    final expiryString = prefs.getString('subscriptionExpiry');
    if (expiryString != null) {
      _subscriptionExpiry = DateTime.tryParse(expiryString);
    }

    notifyListeners();

    if (_available) {
      const ids = {
        'geg_vpn_monthly',
        'geg_vpn_yearly',
        'geg_vpn_lifetime',
      };
      final resp = await _iap.queryProductDetails(ids);
      _products = resp.productDetails;

      debugPrint('[Billing] Found ${_products.length} products: ${_products.map((p) => p.id).join(', ')}');

      _purchaseSub = _iap.purchaseStream.listen(
        _onPurchases,
        onDone: () => _purchaseSub?.cancel(),
        onError: (error) => debugPrint('[Billing] Purchase stream error: $error'),
      );

      notifyListeners();
    } else {
      debugPrint('[Billing] In-app purchase not available');
    }
  }

  void select(String productId) {
    selectedProductId = productId;
    notifyListeners();
  }

  Future<void> subscribe(BuildContext context) async {
    if (selectedProductId == null) {
      debugPrint('[Billing] No product selected');
      return;
    }

    final product = _products.firstWhere(
      (p) => p.id == selectedProductId,
      orElse: () => throw Exception('Product not found: $selectedProductId'),
    );

    try {
      final param = PurchaseParam(productDetails: product);

      if (product.id == 'geg_vpn_lifetime') {
        await _iap.buyNonConsumable(purchaseParam: param);
        debugPrint('[Billing] 🔑 Non-consumable purchase flow started for ${product.id}');
      } else {
        await _iap.buyConsumable(purchaseParam: param, autoConsume: false);
        debugPrint('[Billing] 🔑 Subscription purchase flow started for ${product.id}');
      }
    } catch (e) {
      debugPrint('[Billing] ❌ Purchase initiation failed: $e');
    }
  }

  Future<void> restore() async {
    debugPrint('[Billing] 🔄 Restoring purchases...');
    await _iap.restorePurchases();
  }

  bool isSubscriptionValid() {
    if (!_isPremium) return false;
    if (_subscriptionExpiry == null) return true; // Lifetime plan = no expiry
    return DateTime.now().isBefore(_subscriptionExpiry!);
  }

  String getSubscriptionStatus() {
    if (!_isPremium) return 'Free';
    if (_subscriptionExpiry == null) return 'Lifetime';
    final now = DateTime.now();
    if (now.isAfter(_subscriptionExpiry!)) return 'Expired';
    final daysLeft = _subscriptionExpiry!.difference(now).inDays;
    return daysLeft > 30
        ? '${(daysLeft / 30).floor()} months left'
        : '$daysLeft days left';
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      debugPrint('[Billing] Purchase update: ${p.productID} → ${p.status}');
      switch (p.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _handleSuccessfulPurchase(p);
          break;
        case PurchaseStatus.pending:
          debugPrint('[Billing] ⏳ Purchase pending: ${p.productID}');
          notifyListeners();
          break;
        case PurchaseStatus.error:
          debugPrint('[Billing] ❌ Purchase error: ${p.error}');
          notifyListeners();
          break;
        default:
          break;
      }

      if (p.pendingCompletePurchase) {
        await _iap.completePurchase(p);
        debugPrint('[Billing] ✅ Purchase completed for ${p.productID}');
      }
    }
  }

  Future<void> _handleSuccessfulPurchase(PurchaseDetails p) async {
    _isPremium = true;
    _currentSubscriptionId = p.productID;
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isPremium', true);
    await prefs.setString('currentSubscriptionId', p.productID);

    if (p.productID == 'geg_vpn_monthly') {
      _subscriptionExpiry = DateTime.now().add(const Duration(days: 30));
      await prefs.setString('subscriptionExpiry', _subscriptionExpiry!.toIso8601String());
    } else if (p.productID == 'geg_vpn_yearly') {
      _subscriptionExpiry = DateTime.now().add(const Duration(days: 365));
      await prefs.setString('subscriptionExpiry', _subscriptionExpiry!.toIso8601String());
    } else if (p.productID == 'geg_vpn_lifetime') {
      _subscriptionExpiry = null;
      await prefs.remove('subscriptionExpiry');
    }

    notifyListeners();
    debugPrint('[Billing] 🎉 Purchase successful: ${p.productID}');
  }

  Future<void> cancelSubscription() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isPremium', false);
    await prefs.remove('currentSubscriptionId');
    await prefs.remove('subscriptionExpiry');

    _isPremium = false;
    _currentSubscriptionId = null;
    _subscriptionExpiry = null;

    notifyListeners();
    debugPrint('[Subscription] 🛑 Subscription cancelled');
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    super.dispose();
  }
}