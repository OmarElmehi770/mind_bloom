import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/domain/repositories/notifications_repository.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/marketplace_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit(
    this._repository, {
    this.notificationsRepository,
  }) : super(const CartState());

  final MarketplaceRepository _repository;
  final NotificationsRepository? notificationsRepository;

  void addItem(Product product, {int quantity = 1}) {
    final existingIndex = state.items.indexWhere((i) => i.product.id == product.id);
    List<CartItem> updatedItems;

    if (existingIndex >= 0) {
      final existing = state.items[existingIndex];
      final newQuantity = existing.quantity + quantity;
      updatedItems = List<CartItem>.from(state.items);
      updatedItems[existingIndex] = existing.copyWith(quantity: newQuantity);
    } else {
      updatedItems = [
        ...state.items,
        CartItem(product: product, quantity: quantity),
      ];
    }

    emit(state.copyWith(
      items: updatedItems,
      clearStockValidation: true,
      status: CartStatus.idle,
    ));
  }

  void removeItem(String productId) {
    final updatedItems = state.items.where((i) => i.product.id != productId).toList();
    emit(state.copyWith(
      items: updatedItems,
      clearStockValidation: true,
      status: CartStatus.idle,
    ));
  }

  void updateQuantity(String productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(productId);
      return;
    }

    final updatedItems = state.items.map((i) {
      if (i.product.id == productId) {
        return i.copyWith(quantity: newQuantity);
      }
      return i;
    }).toList();

    emit(state.copyWith(
      items: updatedItems,
      clearStockValidation: true,
      status: CartStatus.idle,
    ));
  }

  void clearCart() {
    emit(const CartState());
  }

  Future<bool> validateStock() async {
    if (state.items.isEmpty) return false;

    emit(state.copyWith(status: CartStatus.validating));

    final result = await _repository.validateStock(state.items);

    return result.when(
      success: (validation) {
        emit(state.copyWith(
          status: CartStatus.idle,
          stockValidation: validation,
        ));
        return validation.isValid;
      },
      failure: (failure) {
        emit(state.copyWith(
          status: CartStatus.failure,
          errorMessage: failure.message,
        ));
        return false;
      },
    );
  }

  Future<Order?> checkout({
    required DeliveryAddress address,
    required String paymentMethod,
  }) async {
    if (state.items.isEmpty) return null;

    emit(state.copyWith(status: CartStatus.checkingOut));

    // 1. Stock check before ordering (FR-34)
    final stockValid = await validateStock();
    if (!stockValid) {
      emit(state.copyWith(
        status: CartStatus.failure,
        errorMessage: 'Some items exceed current partner stock. Please adjust quantities.',
      ));
      return null;
    }

    final params = CreateOrderParams(
      items: state.items,
      deliveryAddress: address,
      paymentMethod: paymentMethod,
      shippingFeeEgp: state.shippingFeeEgp,
    );

    final result = await _repository.createOrder(params);

    return result.when(
      success: (order) {
        emit(state.copyWith(
          status: CartStatus.success,
          items: const [],
          lastCreatedOrder: order,
          clearStockValidation: true,
        ));

        // Append order notification (FR-35)
        notificationsRepository?.addNotification(
          title: 'Order Confirmed (#${order.id})',
          message:
              'Your order of ${order.items.length} item(s) (${order.totalEgp} EGP) was placed and is being prepared.',
          type: NotificationType.order,
          targetRoute: '/me/orders/${order.id}',
        );

        return order;
      },
      failure: (failure) {
        emit(state.copyWith(
          status: CartStatus.failure,
          errorMessage: failure.message,
        ));
        return null;
      },
    );
  }
}
