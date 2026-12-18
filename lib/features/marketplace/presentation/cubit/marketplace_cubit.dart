import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/marketplace_repository.dart';
import 'marketplace_state.dart';

class MarketplaceCubit extends Cubit<MarketplaceState> {
  MarketplaceCubit(this._repository) : super(const MarketplaceState());

  final MarketplaceRepository _repository;

  Future<void> loadProducts() async {
    emit(state.copyWith(status: MarketplaceStatus.loading));

    final result = await _repository.getProducts(
      category: state.selectedCategory == 'All' ? null : state.selectedCategory,
      query: state.searchQuery,
      ageBand: state.selectedAgeBand == 'All' ? null : state.selectedAgeBand,
      approvedOnly: true,
    );

    result.when(
      success: (products) => emit(state.copyWith(
        status: MarketplaceStatus.success,
        products: products,
      )),
      failure: (failure) => emit(state.copyWith(
        status: MarketplaceStatus.failure,
        errorMessage: failure.message,
      )),
    );
  }

  Future<void> loadProductDetail(String id) async {
    // Check in-memory list first
    final existing = state.products.where((p) => p.id == id).firstOrNull;
    if (existing != null) {
      emit(state.copyWith(selectedProduct: existing));
    }

    final result = await _repository.getProductById(id);
    result.when(
      success: (product) => emit(state.copyWith(
        selectedProduct: product,
        status: MarketplaceStatus.success,
      )),
      failure: (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
    );
  }

  void search(String query) {
    emit(state.copyWith(searchQuery: query));
    loadProducts();
  }

  void selectCategory(String category) {
    emit(state.copyWith(selectedCategory: category));
    loadProducts();
  }

  void selectAgeBand(String ageBand) {
    emit(state.copyWith(selectedAgeBand: ageBand));
    loadProducts();
  }

  void clearFilters() {
    emit(const MarketplaceState());
    loadProducts();
  }
}
