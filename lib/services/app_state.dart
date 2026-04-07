import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

/// Global price simulation state — a simple inherited widget replacement
/// using a ValueNotifier approach so widgets can react to live prices.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  // ── User / Auth ────────────────────────────────────────────────────────────
  String userName = '';
  String userEmail = '';
  String userPhone = '';
  bool isLoggedIn = false;

  // KYC Stage 2 fields
  bool isKycComplete = false;
  String? panCard;
  String? aadhaarCard;
  String? gstNumber;
  String? profilePhotoPath; // local path mock

  void quickSignup({required String name, required String email, required String phone}) {
    userName = name;
    userEmail = email;
    userPhone = phone;
    isLoggedIn = true;
    notifyListeners();
  }

  void completeKyc({
    required String pan,
    required String aadhaar,
    required String gst,
    String? photoPath,
  }) {
    panCard = pan;
    aadhaarCard = aadhaar;
    gstNumber = gst;
    profilePhotoPath = photoPath;
    isKycComplete = true;
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    isKycComplete = false;
    userName = '';
    userEmail = '';
    userPhone = '';
    panCard = null;
    aadhaarCard = null;
    gstNumber = null;
    profilePhotoPath = null;
    notifyListeners();
  }

  // ── Prices ─────────────────────────────────────────────────────────────────
  double goldPrice = 160000;
  double silverPrice = 92000;
  double goldChange = 1200;
  double silverChange = 300;

  // Buy screen state
  String selectedMetal = 'gold'; // 'gold' | 'silver'
  int qty = 1;

  // Order details for success screen
  String? lastOrderMetal;
  int? lastOrderQty;
  double? lastOrderPrice;

  static const double purchaseLimit = 8000000;

  final _rand = Random();
  Timer? _priceTimer;

  void startPriceSimulation() {
    _priceTimer?.cancel();
    _priceTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      final gDelta = (_rand.nextDouble() - 0.48) * 400;
      final sDelta = (_rand.nextDouble() - 0.48) * 200;
      goldPrice = (goldPrice + gDelta).clamp(150000, 200000);
      silverPrice = (silverPrice + sDelta).clamp(85000, 120000);
      goldChange += gDelta;
      silverChange += sDelta;
      notifyListeners();
    });
  }

  void stopPriceSimulation() {
    _priceTimer?.cancel();
  }

  void selectMetal(String metal) {
    selectedMetal = metal;
    notifyListeners();
  }

  void setQty(int value) {
    qty = value.clamp(1, 100);
    notifyListeners();
  }

  double get currentPrice => selectedMetal == 'gold' ? goldPrice : silverPrice;
  double get currentChange => selectedMetal == 'gold' ? goldChange : silverChange;
  double get totalAmount => currentPrice * qty;

  String formatINR(double n) {
    if (n >= 10000000) return '₹${(n / 10000000).toStringAsFixed(2)}Cr';
    if (n >= 100000) return '₹${(n / 100000).toStringAsFixed(2)}L';
    final str = n.toStringAsFixed(0);
    if (str.length <= 3) return '₹$str';
    final last3 = str.substring(str.length - 3);
    final rest = str.substring(0, str.length - 3);
    final buf = StringBuffer('₹');
    for (int i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i) % 2 == 0) buf.write(',');
      buf.write(rest[i]);
    }
    buf.write(',$last3');
    return buf.toString();
  }

  @override
  void dispose() {
    _priceTimer?.cancel();
    super.dispose();
  }
}
