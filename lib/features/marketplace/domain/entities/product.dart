import 'package:equatable/equatable.dart';

class ProductReview extends Equatable {
  const ProductReview({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.date,
    required this.verifiedBuyer,
  });

  final String id;
  final String authorName;
  final double rating;
  final String comment;
  final String date;
  final bool verifiedBuyer;

  @override
  List<Object?> get props => [id, authorName, rating, comment, date, verifiedBuyer];
}

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.partnerName,
    required this.description,
    required this.ageBand,
    required this.priceEgp,
    required this.stock,
    required this.isAdminApproved,
    required this.isSuspended,
    required this.rating,
    required this.reviewCount,
    required this.iconName,
    required this.deliveryEstimate,
    this.reviews = const [],
  });

  final String id;
  final String name;
  final String category;
  final String partnerName;
  final String description;
  final String ageBand;
  final int priceEgp;
  final int stock;
  final bool isAdminApproved;
  final bool isSuspended;
  final double rating;
  final int reviewCount;
  final String iconName;
  final String deliveryEstimate;
  final List<ProductReview> reviews;

  bool get isInStock => stock > 0;
  bool get isLowStock => stock > 0 && stock <= 3;
  bool get isAvailableForSale => isAdminApproved && !isSuspended && isInStock;

  Product copyWith({
    int? stock,
    double? rating,
    int? reviewCount,
    List<ProductReview>? reviews,
  }) =>
      Product(
        id: id,
        name: name,
        category: category,
        partnerName: partnerName,
        description: description,
        ageBand: ageBand,
        priceEgp: priceEgp,
        stock: stock ?? this.stock,
        isAdminApproved: isAdminApproved,
        isSuspended: isSuspended,
        rating: rating ?? this.rating,
        reviewCount: reviewCount ?? this.reviewCount,
        iconName: iconName,
        deliveryEstimate: deliveryEstimate,
        reviews: reviews ?? this.reviews,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        partnerName,
        description,
        ageBand,
        priceEgp,
        stock,
        isAdminApproved,
        isSuspended,
        rating,
        reviewCount,
        iconName,
        deliveryEstimate,
        reviews,
      ];
}

class CartItem extends Equatable {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final int quantity;

  int get totalEgp => product.priceEgp * quantity;

  CartItem copyWith({
    int? quantity,
  }) =>
      CartItem(
        product: product,
        quantity: quantity ?? this.quantity,
      );

  @override
  List<Object?> get props => [product, quantity];
}

class DeliveryAddress extends Equatable {
  const DeliveryAddress({
    required this.fullName,
    required this.phoneNumber,
    required this.governorate,
    required this.cityArea,
    required this.streetAddress,
  });

  final String fullName;
  final String phoneNumber;
  final String governorate;
  final String cityArea;
  final String streetAddress;

  @override
  List<Object?> get props => [fullName, phoneNumber, governorate, cityArea, streetAddress];
}

class OrderItem extends Equatable {
  const OrderItem({
    required this.productId,
    required this.productName,
    required this.partnerName,
    required this.priceEgp,
    required this.quantity,
    required this.iconName,
  });

  final String productId;
  final String productName;
  final String partnerName;
  final int priceEgp;
  final int quantity;
  final String iconName;

  int get totalEgp => priceEgp * quantity;

  @override
  List<Object?> get props => [productId, productName, partnerName, priceEgp, quantity, iconName];
}

class TrackingStep extends Equatable {
  const TrackingStep({
    required this.title,
    required this.timestamp,
    required this.description,
    required this.isDone,
  });

  final String title;
  final String timestamp;
  final String description;
  final bool isDone;

  @override
  List<Object?> get props => [title, timestamp, description, isDone];
}

class Order extends Equatable {
  const Order({
    required this.id,
    required this.createdAt,
    required this.status, // 'processing' | 'shipped' | 'delivered' | 'cancelled'
    required this.subtotalEgp,
    required this.shippingFeeEgp,
    required this.totalEgp,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.deliveryAddress,
    required this.items,
    this.deliveryDate,
    this.trackingSteps = const [],
    this.isReviewed = false,
  });

  final String id;
  final DateTime createdAt;
  final String status;
  final DateTime? deliveryDate;
  final int subtotalEgp;
  final int shippingFeeEgp;
  final int totalEgp;
  final String paymentMethod;
  final String paymentStatus;
  final DeliveryAddress deliveryAddress;
  final List<OrderItem> items;
  final List<TrackingStep> trackingSteps;
  final bool isReviewed;

  bool get isDelivered => status == 'delivered';
  bool get isShipped => status == 'shipped';
  bool get isProcessing => status == 'processing';

  Order copyWith({
    String? status,
    DateTime? deliveryDate,
    List<TrackingStep>? trackingSteps,
    bool? isReviewed,
  }) =>
      Order(
        id: id,
        createdAt: createdAt,
        status: status ?? this.status,
        deliveryDate: deliveryDate ?? this.deliveryDate,
        subtotalEgp: subtotalEgp,
        shippingFeeEgp: shippingFeeEgp,
        totalEgp: totalEgp,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
        deliveryAddress: deliveryAddress,
        items: items,
        trackingSteps: trackingSteps ?? this.trackingSteps,
        isReviewed: isReviewed ?? this.isReviewed,
      );

  @override
  List<Object?> get props => [
        id,
        createdAt,
        status,
        deliveryDate,
        subtotalEgp,
        shippingFeeEgp,
        totalEgp,
        paymentMethod,
        paymentStatus,
        deliveryAddress,
        items,
        trackingSteps,
        isReviewed,
      ];
}
