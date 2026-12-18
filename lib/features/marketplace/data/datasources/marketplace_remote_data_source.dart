import '../../../../core/mock/mock_database.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/marketplace_repository.dart';
import '../models/product_models.dart';

abstract interface class MarketplaceRemoteDataSource {
  Future<List<ProductModel>> getProducts({
    String? category,
    String? query,
    String? ageBand,
    bool approvedOnly = true,
  });

  Future<ProductModel> getProductById(String id);

  Future<StockValidationResult> validateStock(List<CartItem> items);

  Future<OrderModel> createOrder(CreateOrderParams params);

  Future<List<OrderModel>> getOrders();

  Future<OrderModel> getOrderById(String id);

  Future<ProductModel> submitProductReview({
    required String productId,
    required String orderId,
    required double rating,
    required String comment,
    required String authorName,
  });
}

class MarketplaceRemoteDataSourceImpl implements MarketplaceRemoteDataSource {
  const MarketplaceRemoteDataSourceImpl(this._db);

  final MockDatabase _db;

  @override
  Future<List<ProductModel>> getProducts({
    String? category,
    String? query,
    String? ageBand,
    bool approvedOnly = true,
  }) async {
    final list = _db.all('products');
    var models = list.map((json) => ProductModel.fromJson(json)).toList();

    if (approvedOnly) {
      models = models.where((p) => p.isAdminApproved && !p.isSuspended).toList();
    }

    if (category != null && category.trim().isNotEmpty && category != 'All') {
      models = models.where((p) => p.category == category).toList();
    }

    if (ageBand != null && ageBand.trim().isNotEmpty && ageBand != 'All') {
      models = models.where((p) => p.ageBand == ageBand || p.ageBand == 'All Ages').toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      models = models
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.partnerName.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q))
          .toList();
    }

    return models;
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    final record = _db.findById('products', id);
    if (record == null) {
      throw Exception('Product not found: $id');
    }
    return ProductModel.fromJson(record);
  }

  @override
  Future<StockValidationResult> validateStock(List<CartItem> items) async {
    final outOfStock = <String, int>{};

    for (final item in items) {
      final record = _db.findById('products', item.product.id);
      final currentStock = record != null ? ((record['stock'] as num?)?.toInt() ?? 0) : 0;
      if (item.quantity > currentStock) {
        outOfStock[item.product.id] = currentStock;
      }
    }

    return StockValidationResult(
      isValid: outOfStock.isEmpty,
      outOfStockItems: outOfStock,
    );
  }

  @override
  Future<OrderModel> createOrder(CreateOrderParams params) async {
    // 1. Verify stock before confirming
    final validation = await validateStock(params.items);
    if (!validation.isValid) {
      throw Exception('Some items in your cart exceed available stock.');
    }

    // 2. Decrement product stock in MockDatabase
    for (final item in params.items) {
      final record = _db.findById('products', item.product.id);
      if (record != null) {
        final currentStock = ((record['stock'] as num?)?.toInt() ?? 0);
        final newStock = (currentStock - item.quantity).clamp(0, 9999);
        await _db.update('products', {
          ...record,
          'id': item.product.id,
          'stock': newStock,
        });
      }
    }

    // 3. Calculate totals
    final subtotal = params.items.fold<int>(0, (sum, i) => sum + i.totalEgp);
    final total = subtotal + params.shippingFeeEgp;
    final orderId = 'ord_${DateTime.now().millisecondsSinceEpoch}';

    final now = DateTime.now();
    final trackingSteps = [
      {
        'title': 'Order Placed',
        'timestamp': '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
        'description': 'Payment verified via ${params.paymentMethod} mock escrow.',
        'isDone': true,
      },
      {
        'title': 'Preparing with Partner',
        'timestamp': 'In Progress',
        'description': 'Items being carefully packed by Egyptian verified partners.',
        'isDone': true,
      },
      {
        'title': 'Out for Delivery',
        'timestamp': 'Estimated Tomorrow',
        'description': 'Dispatched with domestic courier.',
        'isDone': false,
      },
    ];

    final orderJson = <String, dynamic>{
      'id': orderId,
      'createdAt': now.toIso8601String(),
      'status': 'processing',
      'deliveryDate': null,
      'subtotalEgp': subtotal,
      'shippingFeeEgp': params.shippingFeeEgp,
      'totalEgp': total,
      'paymentMethod': params.paymentMethod,
      'paymentStatus': params.paymentMethod == 'Cash on Delivery' ? 'pending_cod' : 'paid',
      'deliveryAddress': DeliveryAddressModel(
        fullName: params.deliveryAddress.fullName,
        phoneNumber: params.deliveryAddress.phoneNumber,
        governorate: params.deliveryAddress.governorate,
        cityArea: params.deliveryAddress.cityArea,
        streetAddress: params.deliveryAddress.streetAddress,
      ).toJson(),
      'items': params.items
          .map((i) => OrderItemModel(
                productId: i.product.id,
                productName: i.product.name,
                partnerName: i.product.partnerName,
                priceEgp: i.product.priceEgp,
                quantity: i.quantity,
                iconName: i.product.iconName,
              ).toJson())
          .toList(),
      'trackingSteps': trackingSteps,
      'isReviewed': false,
    };

    await _db.insert('orders', orderJson);
    return OrderModel.fromJson(orderJson);
  }

  @override
  Future<List<OrderModel>> getOrders() async {
    final list = _db.all('orders');
    final models = list.map((json) => OrderModel.fromJson(json)).toList();
    models.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return models;
  }

  @override
  Future<OrderModel> getOrderById(String id) async {
    final record = _db.findById('orders', id);
    if (record == null) {
      throw Exception('Order not found: $id');
    }
    return OrderModel.fromJson(record);
  }

  @override
  Future<ProductModel> submitProductReview({
    required String productId,
    required String orderId,
    required double rating,
    required String comment,
    required String authorName,
  }) async {
    final productRecord = _db.findById('products', productId);
    if (productRecord == null) {
      throw Exception('Product not found: $productId');
    }

    final reviewId = 'pr_${DateTime.now().millisecondsSinceEpoch}';
    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    final reviewJson = {
      'id': reviewId,
      'authorName': authorName,
      'rating': rating,
      'comment': comment,
      'date': dateStr,
      'verifiedBuyer': true,
    };

    final reviews = List<Map<String, dynamic>>.from(
        (productRecord['reviews'] as List<dynamic>?) ?? []);
    reviews.add(reviewJson);

    final totalScore = reviews.fold<double>(
        0.0, (sum, r) => sum + ((r['rating'] as num?)?.toDouble() ?? 5.0));
    final avgRating =
        double.parse((totalScore / reviews.length).toStringAsFixed(1));

    final updatedProduct = await _db.update('products', {
      ...productRecord,
      'id': productId,
      'reviews': reviews,
      'rating': avgRating,
      'reviewCount': reviews.length,
    });

    // Mark order as reviewed
    final orderRecord = _db.findById('orders', orderId);
    if (orderRecord != null) {
      await _db.update('orders', {
        ...orderRecord,
        'id': orderId,
        'isReviewed': true,
      });
    }

    return ProductModel.fromJson(updatedProduct!);
  }
}
