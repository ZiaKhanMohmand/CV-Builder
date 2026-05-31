// lib/services/premium_service.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PremiumService extends ChangeNotifier {
  static const String _premiumKey = 'is_premium';
  static const String kPremiumMonthly = 'cv_builder_premium_monthly';
  static const String kPremiumYearly = 'cv_builder_premium_yearly';
  static const String kPremiumLifetime = 'cv_builder_premium_lifetime';

  bool _isPremium = false;
  bool _isLoading = false;
  List<ProductDetails> _products = [];
  StreamSubscription<List<PurchaseDetails>>? _purchaseStream;

  bool get isPremium => _isPremium;
  bool get isLoading => _isLoading;
  List<ProductDetails> get products => _products;

  // Free tier limits
  static const int freeTemplates = 1;
  static const int freeMaxCVs = 2;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool(_premiumKey) ?? false;

    final available = await InAppPurchase.instance.isAvailable();
    if (!available) return;

    _purchaseStream = InAppPurchase.instance.purchaseStream.listen(
      _handlePurchaseUpdate,
      onDone: () => _purchaseStream?.cancel(),
      onError: (error) => debugPrint('Purchase stream error: $error'),
    );

    await _loadProducts();
    notifyListeners();
  }

  Future<void> _loadProducts() async {
    const ids = {kPremiumMonthly, kPremiumYearly, kPremiumLifetime};
    final response = await InAppPurchase.instance.queryProductDetails(ids);
    if (response.notFoundIDs.isNotEmpty) {
      debugPrint('Products not found: ${response.notFoundIDs}');
    }
    _products = response.productDetails;
    notifyListeners();
  }

  Future<void> buyPremium(ProductDetails product) async {
    _isLoading = true;
    notifyListeners();
    try {
      final param = PurchaseParam(productDetails: product);
      if (product.id == kPremiumLifetime) {
        await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      } else {
        await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      }
    } catch (e) {
      debugPrint('Purchase error: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> restorePurchases() async {
    _isLoading = true;
    notifyListeners();
    await InAppPurchase.instance.restorePurchases();
    _isLoading = false;
    notifyListeners();
  }

  void _handlePurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        await _setPremium(true);
        await InAppPurchase.instance.completePurchase(purchase);
      } else if (purchase.status == PurchaseStatus.error) {
        debugPrint('Purchase error: ${purchase.error}');
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _setPremium(bool value) async {
    _isPremium = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, value);
    notifyListeners();
  }

  // Dev/debug unlock
  Future<void> debugUnlockPremium() async {
    await _setPremium(true);
  }

  bool canUseTemplate(int templateIndex) {
    if (_isPremium) return true;
    return templateIndex < freeTemplates;
  }

  bool canCreateMoreCVs(int currentCount) {
    if (_isPremium) return true;
    return currentCount < freeMaxCVs;
  }

  @override
  void dispose() {
    _purchaseStream?.cancel();
    super.dispose();
  }
}

// Pricing cards data
class PremiumPlan {
  final String id;
  final String name;
  final String price;
  final String period;
  final List<String> features;
  final bool isPopular;

  const PremiumPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    required this.features,
    this.isPopular = false,
  });
}

const List<PremiumPlan> premiumPlans = [
  PremiumPlan(
    id: 'cv_builder_premium_monthly',
    name: 'Monthly',
    price: '\$2.99',
    period: '/month',
    features: [
      'All 8 premium templates',
      'Unlimited CVs',
      'No watermark on PDF',
      'Priority support',
    ],
  ),
  PremiumPlan(
    id: 'cv_builder_premium_yearly',
    name: 'Yearly',
    price: '\$14.99',
    period: '/year',
    features: [
      'All 8 premium templates',
      'Unlimited CVs',
      'No watermark on PDF',
      'Priority support',
      'Save 58%',
    ],
    isPopular: true,
  ),
  PremiumPlan(
    id: 'cv_builder_premium_lifetime',
    name: 'Lifetime',
    price: '\$29.99',
    period: 'one-time',
    features: [
      'All 8 premium templates',
      'Unlimited CVs',
      'No watermark on PDF',
      'Priority support',
      'All future templates',
    ],
  ),
];
