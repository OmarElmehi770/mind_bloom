import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/marketplace/domain/entities/product.dart';
import 'package:mommies_groub/features/marketplace/domain/repositories/marketplace_repository.dart';
import 'package:mommies_groub/features/marketplace/presentation/cubit/cart_cubit.dart';
import 'package:mommies_groub/features/marketplace/presentation/cubit/cart_state.dart';
import 'package:mommies_groub/features/notifications/domain/entities/app_notification.dart';
import 'package:mommies_groub/features/notifications/domain/repositories/notifications_repository.dart';

class MockMarketplaceRepository extends Mock implements MarketplaceRepository {}
class MockNotificationsRepository extends Mock implements NotificationsRepository {}

void main() {
  late MockMarketplaceRepository mockMarketplaceRepository;
  late MockNotificationsRepository mockNotificationsRepository;
  late CartCubit cubit;

  const sampleProduct1 = Product(
    id: 'prod_1',
    name: 'Textured Sensory Chew',
    category: 'Sensory Toys',
    partnerName: 'BloomKids Egypt',
    description: 'Sensory teether',
    ageBand: '0–2 yrs',
    priceEgp: 200,
    stock: 5,
    isAdminApproved: true,
    isSuspended: false,
    rating: 4.8,
    reviewCount: 10,
    iconName: 'toys',
    deliveryEstimate: '2-3 days',
    reviews: [],
  );

  const sampleProduct2 = Product(
    id: 'prod_2',
    name: 'Bilingual Speech Stimulation Flashcards',
    category: 'Speech & Language',
    partnerName: 'NileSpeech Solutions',
    description: 'Flashcards',
    ageBand: '1–3 yrs',
    priceEgp: 350,
    stock: 8,
    isAdminApproved: true,
    isSuspended: false,
    rating: 4.9,
    reviewCount: 22,
    iconName: 'record_voice_over',
    deliveryEstimate: '2-3 days',
    reviews: [],
  );

  setUpAll(() {
    registerFallbackValue(const CreateOrderParams(
      items: [],
      deliveryAddress: DeliveryAddress(
        fullName: '',
        phoneNumber: '',
        governorate: '',
        cityArea: '',
        streetAddress: '',
      ),
      paymentMethod: '',
      shippingFeeEgp: 0,
    ));
    registerFallbackValue(NotificationType.order);
  });

  setUp(() {
    mockMarketplaceRepository = MockMarketplaceRepository();
    mockNotificationsRepository = MockNotificationsRepository();
    cubit = CartCubit(
      mockMarketplaceRepository,
      notificationsRepository: mockNotificationsRepository,
    );
  });

  tearDown(() => cubit.close());

  group('CartCubit', () {
    test('initial state has empty cart and 0 totals', () {
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.itemCount, 0);
      expect(cubit.state.subtotalEgp, 0);
      expect(cubit.state.shippingFeeEgp, 0);
      expect(cubit.state.totalEgp, 0);
    });

    test('addItem adds new product to cart', () {
      cubit.addItem(sampleProduct1, quantity: 2);

      expect(cubit.state.items.length, 1);
      expect(cubit.state.itemCount, 2);
      expect(cubit.state.subtotalEgp, 400); // 200 * 2
      expect(cubit.state.shippingFeeEgp, 40); // Under 500 EGP threshold (40 EGP)
      expect(cubit.state.totalEgp, 440);
    });

    test('addItem increments quantity if already in cart', () {
      cubit.addItem(sampleProduct1, quantity: 1);
      cubit.addItem(sampleProduct1, quantity: 2);

      expect(cubit.state.items.length, 1);
      expect(cubit.state.itemCount, 3);
      expect(cubit.state.subtotalEgp, 600);
      expect(cubit.state.shippingFeeEgp, 0); // >= 500 unlocked FREE delivery!
      expect(cubit.state.totalEgp, 600);
    });

    test('removeItem removes product completely', () {
      cubit.addItem(sampleProduct1);
      cubit.addItem(sampleProduct2);
      expect(cubit.state.items.length, 2);

      cubit.removeItem('prod_1');
      expect(cubit.state.items.length, 1);
      expect(cubit.state.items.first.product.id, 'prod_2');
    });

    test('updateQuantity modifies quantity or removes when <= 0', () {
      cubit.addItem(sampleProduct1, quantity: 3);

      cubit.updateQuantity('prod_1', 1);
      expect(cubit.state.items.first.quantity, 1);

      cubit.updateQuantity('prod_1', 0);
      expect(cubit.state.items, isEmpty);
    });

    test('validateStock checks available partner inventory (FR-34)', () async {
      cubit.addItem(sampleProduct1, quantity: 2);

      when(() => mockMarketplaceRepository.validateStock(any()))
          .thenAnswer((_) async => const Ok(StockValidationResult(isValid: true)));

      final isValid = await cubit.validateStock();

      expect(isValid, isTrue);
      expect(cubit.state.stockValidation?.isValid, isTrue);
    });

    test('checkout creates order and dispatches notification on success (FR-35)', () async {
      cubit.addItem(sampleProduct1, quantity: 3);

      when(() => mockMarketplaceRepository.validateStock(any()))
          .thenAnswer((_) async => const Ok(StockValidationResult(isValid: true)));

      final createdOrder = Order(
        id: 'ord_999',
        createdAt: DateTime.now(),
        status: 'processing',
        subtotalEgp: 600,
        shippingFeeEgp: 0,
        totalEgp: 600,
        paymentMethod: 'vodafone_cash',
        paymentStatus: 'paid',
        deliveryAddress: const DeliveryAddress(
          fullName: 'Nour El-Din',
          phoneNumber: '01012345678',
          governorate: 'Cairo',
          cityArea: 'Zamalek',
          streetAddress: '14 Al-Gezira St',
        ),
        items: const [
          OrderItem(
            productId: 'prod_1',
            productName: 'Textured Sensory Chew',
            partnerName: 'BloomKids Egypt',
            priceEgp: 200,
            quantity: 3,
            iconName: 'toys',
          ),
        ],
      );

      when(() => mockMarketplaceRepository.createOrder(any()))
          .thenAnswer((_) async => Ok(createdOrder));

      when(
        () => mockNotificationsRepository.addNotification(
          title: any(named: 'title'),
          message: any(named: 'message'),
          type: any(named: 'type'),
          targetRoute: any(named: 'targetRoute'),
        ),
      ).thenAnswer((_) async => Ok(AppNotification(
            id: 'n_1',
            title: '',
            message: '',
            type: NotificationType.order,
            timestamp: DateTime.now(),
            isRead: false,
          )));

      final order = await cubit.checkout(
        address: const DeliveryAddress(
          fullName: 'Nour El-Din',
          phoneNumber: '01012345678',
          governorate: 'Cairo',
          cityArea: 'Zamalek',
          streetAddress: '14 Al-Gezira St',
        ),
        paymentMethod: 'vodafone_cash',
      );

      expect(order, isNotNull);
      expect(order?.id, 'ord_999');
      expect(cubit.state.status, CartStatus.success);
      expect(cubit.state.items, isEmpty); // Cart cleared after checkout

      verify(() => mockNotificationsRepository.addNotification(
            title: any(named: 'title'),
            message: any(named: 'message'),
            type: NotificationType.order,
            targetRoute: '/me/orders/ord_999',
          )).called(1);
    });
  });
}
