import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/marketplace/domain/entities/product.dart';
import 'package:mommies_groub/features/marketplace/domain/repositories/marketplace_repository.dart';
import 'package:mommies_groub/features/marketplace/presentation/cubit/marketplace_cubit.dart';
import 'package:mommies_groub/features/marketplace/presentation/cubit/marketplace_state.dart';

class MockMarketplaceRepository extends Mock implements MarketplaceRepository {}

void main() {
  late MockMarketplaceRepository mockRepository;
  late MarketplaceCubit cubit;

  const sampleProduct = Product(
    id: 'prod_1',
    name: 'Textured Sensory Chew & Teether Ring',
    category: 'Sensory Toys',
    partnerName: 'BloomKids Egypt',
    description: 'Medical-grade silicone sensory teether designed for calming oral sensory-seeking behaviors.',
    ageBand: '0–2 yrs',
    priceEgp: 220,
    stock: 12,
    isAdminApproved: true,
    isSuspended: false,
    rating: 4.8,
    reviewCount: 34,
    iconName: 'toys',
    deliveryEstimate: '2-3 business days',
    reviews: [],
  );

  setUp(() {
    mockRepository = MockMarketplaceRepository();
    cubit = MarketplaceCubit(mockRepository);
  });

  tearDown(() => cubit.close());

  group('MarketplaceCubit', () {
    test('initial state has empty products and default filters', () {
      expect(cubit.state.status, MarketplaceStatus.initial);
      expect(cubit.state.products, isEmpty);
      expect(cubit.state.selectedCategory, 'All');
      expect(cubit.state.selectedAgeBand, 'All');
      expect(cubit.state.searchQuery, isEmpty);
    });

    test('loadProducts populates products list on success', () async {
      when(
        () => mockRepository.getProducts(
          category: any(named: 'category'),
          query: any(named: 'query'),
          ageBand: any(named: 'ageBand'),
          approvedOnly: any(named: 'approvedOnly'),
        ),
      ).thenAnswer((_) async => const Ok([sampleProduct]));

      await cubit.loadProducts();

      expect(cubit.state.status, MarketplaceStatus.success);
      expect(cubit.state.products.length, 1);
      expect(cubit.state.products.first.id, 'prod_1');
    });

    test('selectCategory updates selectedCategory in state and reloads', () async {
      when(
        () => mockRepository.getProducts(
          category: any(named: 'category'),
          query: any(named: 'query'),
          ageBand: any(named: 'ageBand'),
          approvedOnly: any(named: 'approvedOnly'),
        ),
      ).thenAnswer((_) async => const Ok([sampleProduct]));

      cubit.selectCategory('Sensory Toys');
      expect(cubit.state.selectedCategory, 'Sensory Toys');

      verify(
        () => mockRepository.getProducts(
          category: 'Sensory Toys',
          query: '',
          ageBand: null,
          approvedOnly: true,
        ),
      ).called(1);
    });

    test('selectAgeBand updates selectedAgeBand and queries repo', () async {
      when(
        () => mockRepository.getProducts(
          category: any(named: 'category'),
          query: any(named: 'query'),
          ageBand: any(named: 'ageBand'),
          approvedOnly: any(named: 'approvedOnly'),
        ),
      ).thenAnswer((_) async => const Ok([sampleProduct]));

      cubit.selectAgeBand('0–2 yrs');
      expect(cubit.state.selectedAgeBand, '0–2 yrs');

      verify(
        () => mockRepository.getProducts(
          category: null,
          query: '',
          ageBand: '0–2 yrs',
          approvedOnly: true,
        ),
      ).called(1);
    });

    test('loadProductDetail fetches single product and sets selectedProduct', () async {
      when(() => mockRepository.getProductById('prod_1'))
          .thenAnswer((_) async => const Ok(sampleProduct));

      await cubit.loadProductDetail('prod_1');

      expect(cubit.state.selectedProduct, sampleProduct);
      verify(() => mockRepository.getProductById('prod_1')).called(1);
    });
  });
}
