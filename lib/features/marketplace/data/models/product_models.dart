import '../../domain/entities/product.dart';

class ProductReviewModel {
  const ProductReviewModel({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.date,
    required this.verifiedBuyer,
  });

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) =>
      ProductReviewModel(
        id: json['id'] as String,
        authorName: json['authorName'] as String,
        rating: (json['rating'] as num).toDouble(),
        comment: json['comment'] as String,
        date: json['date'] as String,
        verifiedBuyer: (json['verifiedBuyer'] as bool?) ?? true,
      );

  final String id;
  final String authorName;
  final double rating;
  final String comment;
  final String date;
  final bool verifiedBuyer;

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorName': authorName,
        'rating': rating,
        'comment': comment,
        'date': date,
        'verifiedBuyer': verifiedBuyer,
      };

  ProductReview toEntity() => ProductReview(
        id: id,
        authorName: authorName,
        rating: rating,
        comment: comment,
        date: date,
        verifiedBuyer: verifiedBuyer,
      );
}

class ProductModel {
  const ProductModel({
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

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      partnerName: json['partnerName'] as String,
      description: json['description'] as String,
      ageBand: json['ageBand'] as String,
      priceEgp: (json['priceEgp'] as num).toInt(),
      stock: (json['stock'] as num).toInt(),
      isAdminApproved: (json['isAdminApproved'] as bool?) ?? false,
      isSuspended: (json['isSuspended'] as bool?) ?? false,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: (json['reviewCount'] as num).toInt(),
      iconName: (json['iconName'] as String?) ?? 'shopping_bag',
      deliveryEstimate: json['deliveryEstimate'] as String,
      reviews: (json['reviews'] as List<dynamic>?)
              ?.map((r) => ProductReviewModel.fromJson(r as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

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
  final List<ProductReviewModel> reviews;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'partnerName': partnerName,
        'description': description,
        'ageBand': ageBand,
        'priceEgp': priceEgp,
        'stock': stock,
        'isAdminApproved': isAdminApproved,
        'isSuspended': isSuspended,
        'rating': rating,
        'reviewCount': reviewCount,
        'iconName': iconName,
        'deliveryEstimate': deliveryEstimate,
        'reviews': reviews.map((r) => r.toJson()).toList(),
      };

  Product toEntity() => Product(
        id: id,
        name: name,
        category: category,
        partnerName: partnerName,
        description: description,
        ageBand: ageBand,
        priceEgp: priceEgp,
        stock: stock,
        isAdminApproved: isAdminApproved,
        isSuspended: isSuspended,
        rating: rating,
        reviewCount: reviewCount,
        iconName: iconName,
        deliveryEstimate: deliveryEstimate,
        reviews: reviews.map((r) => r.toEntity()).toList(),
      );
}

class DeliveryAddressModel {
  const DeliveryAddressModel({
    required this.fullName,
    required this.phoneNumber,
    required this.governorate,
    required this.cityArea,
    required this.streetAddress,
  });

  factory DeliveryAddressModel.fromJson(Map<String, dynamic> json) =>
      DeliveryAddressModel(
        fullName: json['fullName'] as String,
        phoneNumber: json['phoneNumber'] as String,
        governorate: json['governorate'] as String,
        cityArea: json['cityArea'] as String,
        streetAddress: json['streetAddress'] as String,
      );

  final String fullName;
  final String phoneNumber;
  final String governorate;
  final String cityArea;
  final String streetAddress;

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'governorate': governorate,
        'cityArea': cityArea,
        'streetAddress': streetAddress,
      };

  DeliveryAddress toEntity() => DeliveryAddress(
        fullName: fullName,
        phoneNumber: phoneNumber,
        governorate: governorate,
        cityArea: cityArea,
        streetAddress: streetAddress,
      );
}

class OrderItemModel {
  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.partnerName,
    required this.priceEgp,
    required this.quantity,
    required this.iconName,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
        productId: json['productId'] as String,
        productName: json['productName'] as String,
        partnerName: json['partnerName'] as String,
        priceEgp: (json['priceEgp'] as num).toInt(),
        quantity: (json['quantity'] as num).toInt(),
        iconName: (json['iconName'] as String?) ?? 'shopping_bag',
      );

  final String productId;
  final String productName;
  final String partnerName;
  final int priceEgp;
  final int quantity;
  final String iconName;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'productName': productName,
        'partnerName': partnerName,
        'priceEgp': priceEgp,
        'quantity': quantity,
        'iconName': iconName,
      };

  OrderItem toEntity() => OrderItem(
        productId: productId,
        productName: productName,
        partnerName: partnerName,
        priceEgp: priceEgp,
        quantity: quantity,
        iconName: iconName,
      );
}

class TrackingStepModel {
  const TrackingStepModel({
    required this.title,
    required this.timestamp,
    required this.description,
    required this.isDone,
  });

  factory TrackingStepModel.fromJson(Map<String, dynamic> json) =>
      TrackingStepModel(
        title: json['title'] as String,
        timestamp: json['timestamp'] as String,
        description: json['description'] as String,
        isDone: (json['isDone'] as bool?) ?? false,
      );

  final String title;
  final String timestamp;
  final String description;
  final bool isDone;

  Map<String, dynamic> toJson() => {
        'title': title,
        'timestamp': timestamp,
        'description': description,
        'isDone': isDone,
      };

  TrackingStep toEntity() => TrackingStep(
        title: title,
        timestamp: timestamp,
        description: description,
        isDone: isDone,
      );
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.createdAt,
    required this.status,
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

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        status: json['status'] as String,
        deliveryDate: json['deliveryDate'] != null
            ? DateTime.parse(json['deliveryDate'] as String)
            : null,
        subtotalEgp: (json['subtotalEgp'] as num).toInt(),
        shippingFeeEgp: (json['shippingFeeEgp'] as num).toInt(),
        totalEgp: (json['totalEgp'] as num).toInt(),
        paymentMethod: json['paymentMethod'] as String,
        paymentStatus: json['paymentStatus'] as String,
        deliveryAddress: DeliveryAddressModel.fromJson(
            json['deliveryAddress'] as Map<String, dynamic>),
        items: (json['items'] as List<dynamic>)
            .map((i) => OrderItemModel.fromJson(i as Map<String, dynamic>))
            .toList(),
        trackingSteps: (json['trackingSteps'] as List<dynamic>?)
                ?.map((s) => TrackingStepModel.fromJson(s as Map<String, dynamic>))
                .toList() ??
            const [],
        isReviewed: (json['isReviewed'] as bool?) ?? false,
      );

  final String id;
  final DateTime createdAt;
  final String status;
  final DateTime? deliveryDate;
  final int subtotalEgp;
  final int shippingFeeEgp;
  final int totalEgp;
  final String paymentMethod;
  final String paymentStatus;
  final DeliveryAddressModel deliveryAddress;
  final List<OrderItemModel> items;
  final List<TrackingStepModel> trackingSteps;
  final bool isReviewed;

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'status': status,
        'deliveryDate': deliveryDate?.toIso8601String(),
        'subtotalEgp': subtotalEgp,
        'shippingFeeEgp': shippingFeeEgp,
        'totalEgp': totalEgp,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'deliveryAddress': deliveryAddress.toJson(),
        'items': items.map((i) => i.toJson()).toList(),
        'trackingSteps': trackingSteps.map((s) => s.toJson()).toList(),
        'isReviewed': isReviewed,
      };

  Order toEntity() => Order(
        id: id,
        createdAt: createdAt,
        status: status,
        deliveryDate: deliveryDate,
        subtotalEgp: subtotalEgp,
        shippingFeeEgp: shippingFeeEgp,
        totalEgp: totalEgp,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
        deliveryAddress: deliveryAddress.toEntity(),
        items: items.map((i) => i.toEntity()).toList(),
        trackingSteps: trackingSteps.map((s) => s.toEntity()).toList(),
        isReviewed: isReviewed,
      );
}
