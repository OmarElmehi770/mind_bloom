import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/marketplace_repository.dart';
import '../datasources/marketplace_remote_data_source.dart';

class MarketplaceRepositoryImpl implements MarketplaceRepository {
  const MarketplaceRepositoryImpl(this._remoteDataSource);

  final MarketplaceRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<Product>>> getProducts({
    String? category,
    String? query,
    String? ageBand,
    bool approvedOnly = true,
  }) async {
    try {
      final models = await _remoteDataSource.getProducts(
        category: category,
        query: query,
        ageBand: ageBand,
        approvedOnly: approvedOnly,
      );
      return Ok(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Product>> getProductById(String id) async {
    try {
      final model = await _remoteDataSource.getProductById(id);
      return Ok(model.toEntity());
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<StockValidationResult>> validateStock(List<CartItem> items) async {
    try {
      final result = await _remoteDataSource.validateStock(items);
      return Ok(result);
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Order>> createOrder(CreateOrderParams params) async {
    try {
      final model = await _remoteDataSource.createOrder(params);
      return Ok(model.toEntity());
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<Order>>> getOrders() async {
    try {
      final models = await _remoteDataSource.getOrders();
      return Ok(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Order>> getOrderById(String id) async {
    try {
      final model = await _remoteDataSource.getOrderById(id);
      return Ok(model.toEntity());
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Product>> submitProductReview({
    required String productId,
    required String orderId,
    required double rating,
    required String comment,
    required String authorName,
  }) async {
    try {
      final model = await _remoteDataSource.submitProductReview(
        productId: productId,
        orderId: orderId,
        rating: rating,
        comment: comment,
        authorName: authorName,
      );
      return Ok(model.toEntity());
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }
}
