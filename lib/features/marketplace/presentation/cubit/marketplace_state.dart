import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';

enum MarketplaceStatus { initial, loading, success, failure }

class MarketplaceState extends Equatable {
  const MarketplaceState({
    this.status = MarketplaceStatus.initial,
    this.products = const [],
    this.searchQuery = '',
    this.selectedCategory = 'All',
    this.selectedAgeBand = 'All',
    this.selectedProduct,
    this.errorMessage,
  });

  final MarketplaceStatus status;
  final List<Product> products;
  final String searchQuery;
  final String selectedCategory; // 'All', 'Sensory Toys', 'Speech & Language', 'Fine Motor', 'Parenting Books', 'Feeding & Sleep'
  final String selectedAgeBand; // 'All', '0–2 yrs', '1–3 yrs', '2–5 yrs', '3–6 yrs'
  final Product? selectedProduct;
  final String? errorMessage;

  MarketplaceState copyWith({
    MarketplaceStatus? status,
    List<Product>? products,
    String? searchQuery,
    String? selectedCategory,
    String? selectedAgeBand,
    Product? selectedProduct,
    String? errorMessage,
  }) =>
      MarketplaceState(
        status: status ?? this.status,
        products: products ?? this.products,
        searchQuery: searchQuery ?? this.searchQuery,
        selectedCategory: selectedCategory ?? this.selectedCategory,
        selectedAgeBand: selectedAgeBand ?? this.selectedAgeBand,
        selectedProduct: selectedProduct ?? this.selectedProduct,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        products,
        searchQuery,
        selectedCategory,
        selectedAgeBand,
        selectedProduct,
        errorMessage,
      ];
}
