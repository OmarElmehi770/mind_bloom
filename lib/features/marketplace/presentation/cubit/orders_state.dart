import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';

enum OrdersStatus { initial, loading, success, failure }

class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrdersStatus.initial,
    this.orders = const [],
    this.selectedOrder,
    this.actionOrderId,
    this.errorMessage,
  });

  final OrdersStatus status;
  final List<Order> orders;
  final Order? selectedOrder;
  final String? actionOrderId;
  final String? errorMessage;

  OrdersState copyWith({
    OrdersStatus? status,
    List<Order>? orders,
    Order? selectedOrder,
    String? actionOrderId,
    String? errorMessage,
  }) =>
      OrdersState(
        status: status ?? this.status,
        orders: orders ?? this.orders,
        selectedOrder: selectedOrder ?? this.selectedOrder,
        actionOrderId: actionOrderId,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        orders,
        selectedOrder,
        actionOrderId,
        errorMessage,
      ];
}
