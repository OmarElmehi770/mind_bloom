import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/marketplace_repository.dart';

enum CartStatus { idle, validating, checkingOut, success, failure }

class CartState extends Equatable {
  const CartState({
    this.items = const [],
    this.status = CartStatus.idle,
    this.stockValidation,
    this.lastCreatedOrder,
    this.errorMessage,
  });

  final List<CartItem> items;
  final CartStatus status;
  final StockValidationResult? stockValidation;
  final Order? lastCreatedOrder;
  final String? errorMessage;

  int get itemCount => items.fold<int>(0, (sum, i) => sum + i.quantity);

  int get subtotalEgp => items.fold<int>(0, (sum, i) => sum + i.totalEgp);

  // Free shipping above 500 EGP in Egypt, otherwise 40 EGP
  int get shippingFeeEgp {
    if (items.isEmpty) return 0;
    return subtotalEgp >= 500 ? 0 : 40;
  }

  int get totalEgp => subtotalEgp + shippingFeeEgp;

  bool get isEmpty => items.isEmpty;

  bool get isStockValid => stockValidation == null || stockValidation!.isValid;

  CartState copyWith({
    List<CartItem>? items,
    CartStatus? status,
    StockValidationResult? stockValidation,
    bool clearStockValidation = false,
    Order? lastCreatedOrder,
    String? errorMessage,
  }) =>
      CartState(
        items: items ?? this.items,
        status: status ?? this.status,
        stockValidation: clearStockValidation
            ? null
            : (stockValidation ?? this.stockValidation),
        lastCreatedOrder: lastCreatedOrder ?? this.lastCreatedOrder,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        items,
        status,
        stockValidation,
        lastCreatedOrder,
        errorMessage,
      ];
}
