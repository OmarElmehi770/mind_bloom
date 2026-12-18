import '../../../../core/result/result.dart';
import '../entities/product.dart';

class StockValidationResult {
  const StockValidationResult({
    required this.isValid,
    this.outOfStockItems = const {},
  });

  final bool isValid;
  /// Maps productId to current available stock
  final Map<String, int> outOfStockItems;
}

class CreateOrderParams {
  const CreateOrderParams({
    required this.items,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.shippingFeeEgp,
  });

  final List<CartItem> items;
  final DeliveryAddress deliveryAddress;
  final String paymentMethod;
  final int shippingFeeEgp;
}

abstract interface class MarketplaceRepository {
  Future<Result<List<Product>>> getProducts({
    String? category,
    String? query,
    String? ageBand,
    bool approvedOnly = true,
  });

  Future<Result<Product>> getProductById(String id);

  Future<Result<StockValidationResult>> validateStock(List<CartItem> items);

  Future<Result<Order>> createOrder(CreateOrderParams params);

  Future<Result<List<Order>>> getOrders();

  Future<Result<Order>> getOrderById(String id);

  Future<Result<Product>> submitProductReview({
    required String productId,
    required String orderId,
    required double rating,
    required String comment,
    required String authorName,
  });
}
