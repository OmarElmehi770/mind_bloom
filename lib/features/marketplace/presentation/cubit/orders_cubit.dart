import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/marketplace_repository.dart';
import 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repository) : super(const OrdersState());

  final MarketplaceRepository _repository;

  Future<void> loadOrders() async {
    emit(state.copyWith(status: OrdersStatus.loading));

    final result = await _repository.getOrders();

    result.when(
      success: (orders) => emit(state.copyWith(
        status: OrdersStatus.success,
        orders: orders,
      )),
      failure: (failure) => emit(state.copyWith(
        status: OrdersStatus.failure,
        errorMessage: failure.message,
      )),
    );
  }

  Future<void> loadOrderDetail(String orderId) async {
    emit(state.copyWith(actionOrderId: orderId));

    final result = await _repository.getOrderById(orderId);

    result.when(
      success: (order) => emit(state.copyWith(
        selectedOrder: order,
        actionOrderId: null,
      )),
      failure: (failure) => emit(state.copyWith(
        errorMessage: failure.message,
        actionOrderId: null,
      )),
    );
  }

  Future<bool> submitReview({
    required String productId,
    required String orderId,
    required double rating,
    required String comment,
    required String authorName,
  }) async {
    emit(state.copyWith(actionOrderId: orderId));

    final result = await _repository.submitProductReview(
      productId: productId,
      orderId: orderId,
      rating: rating,
      comment: comment,
      authorName: authorName,
    );

    return result.when(
      success: (_) {
        final updatedOrders = state.orders.map((o) {
          if (o.id == orderId) {
            return o.copyWith(isReviewed: true);
          }
          return o;
        }).toList();

        final updatedSelected = state.selectedOrder?.id == orderId
            ? state.selectedOrder?.copyWith(isReviewed: true)
            : state.selectedOrder;

        emit(state.copyWith(
          orders: updatedOrders,
          selectedOrder: updatedSelected,
          actionOrderId: null,
        ));
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(
          errorMessage: failure.message,
          actionOrderId: null,
        ));
        return false;
      },
    );
  }
}
