import '../models/metal_price_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  // ─── Auth ─────────────────────────────────────────────────────────────────

  Future<UserModel?> login(String email, String password) async {
    try {
      // TODO: Implement actual API call
      // final response = await http.post(
      //   Uri.parse('$_baseUrl/auth/login'),
      //   body: {'email': email, 'password': password},
      // );
      // return UserModel.fromJson(jsonDecode(response.body)['data']);
      throw UnimplementedError('login not implemented');
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> signup({
    required String fullName,
    required String email,
    required String password,
    required String phoneNumber,
  }) async {
    try {
      // TODO: Implement actual API call
      throw UnimplementedError('signup not implemented');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    // TODO: Implement logout (clear tokens, etc.)
  }

  // ─── Metal Prices ──────────────────────────────────────────────────────────

  Future<List<MetalPriceModel>> fetchMetalPrices() async {
    try {
      // TODO: Implement actual API call
      // Returns mock data for now
      return _mockMetalPrices();
    } catch (e) {
      rethrow;
    }
  }

  Future<MetalPriceModel?> fetchMetalPrice(String symbol) async {
    try {
      final prices = await fetchMetalPrices();
      return prices.firstWhere(
        (p) => p.symbol == symbol,
        orElse: () => throw Exception('Metal not found: $symbol'),
      );
    } catch (e) {
      rethrow;
    }
  }

  // ─── Orders ────────────────────────────────────────────────────────────────

  Future<OrderModel?> placeOrder({
    required String userId,
    required String metalName,
    required OrderType orderType,
    required double quantity,
    required double pricePerUnit,
  }) async {
    try {
      // TODO: Implement actual API call
      throw UnimplementedError('placeOrder not implemented');
    } catch (e) {
      rethrow;
    }
  }

  Future<List<OrderModel>> fetchOrders(String userId) async {
    try {
      // TODO: Implement actual API call
      return [];
    } catch (e) {
      rethrow;
    }
  }

  // ─── Mock Data ──────────────────────────────────────────────────────────────

  List<MetalPriceModel> _mockMetalPrices() {
    final now = DateTime.now();
    return [
      MetalPriceModel(
        symbol: 'GOLD',
        name: 'Gold',
        currentPrice: 63450.0,
        previousPrice: 63100.0,
        changePercent: 0.55,
        high: 63800.0,
        low: 62900.0,
        unit: '10g',
        lastUpdated: now,
      ),
      MetalPriceModel(
        symbol: 'SILVER',
        name: 'Silver',
        currentPrice: 75200.0,
        previousPrice: 75800.0,
        changePercent: -0.79,
        high: 76000.0,
        low: 74800.0,
        unit: 'kg',
        lastUpdated: now,
      ),
      MetalPriceModel(
        symbol: 'COPPER',
        name: 'Copper',
        currentPrice: 798.0,
        previousPrice: 790.0,
        changePercent: 1.01,
        high: 805.0,
        low: 788.0,
        unit: 'kg',
        lastUpdated: now,
      ),
      MetalPriceModel(
        symbol: 'CRUDEOIL',
        name: 'Crude Oil',
        currentPrice: 6420.0,
        previousPrice: 6380.0,
        changePercent: 0.63,
        high: 6480.0,
        low: 6350.0,
        unit: 'bbl',
        lastUpdated: now,
      ),
    ];
  }
}
