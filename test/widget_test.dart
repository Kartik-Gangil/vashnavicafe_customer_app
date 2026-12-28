import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/storage/storage_service.dart';
import 'package:customer_app/core/theme/app_theme.dart';
import 'package:customer_app/data/models/cart_item.dart';
import 'package:customer_app/data/models/menu_item.dart';
import 'package:customer_app/data/models/order.dart';
import 'package:customer_app/data/models/order_item.dart';
import 'package:customer_app/data/models/session.dart';
import 'package:customer_app/features/cart/screens/cart_screen.dart';
import 'package:customer_app/features/checkout/screens/payment_screen.dart';
import 'package:customer_app/features/checkout/screens/use_coins_screen.dart';
import 'package:customer_app/features/home/screens/home_screen.dart';
import 'package:customer_app/features/onboarding/screens/login_screen.dart';
import 'package:customer_app/features/onboarding/screens/otp_screen.dart';
import 'package:customer_app/features/orders/screens/orders_screen.dart';
import 'package:customer_app/features/orders/screens/rewards_screen.dart';
import 'package:customer_app/features/profile/screens/profile_screen.dart';
import 'package:customer_app/features/profile/screens/support_chat_screen.dart';
import 'package:customer_app/state/app_state.dart';
import 'package:customer_app/state/providers.dart';

AppStateNotifier _testNotifier({List<CartItem> cart = const []}) {
  return AppStateNotifier(
    StorageService.instance,
    hydrateOnInit: false,
    initialState: AppState(
      hydrated: true,
      session: const Session(phone: '9876543210', name: 'Rahul Sharma', email: 'rahul@gmail.com'),
      cart: cart,
      favoriteIds: const ['paneer-momos'],
      registrationDraft: null,
      latestOrder: const Order(
        id: 'VC24751236',
        date: 'Today · 07:45 PM',
        items: [
          OrderItem(
            food: MenuItem(
              id: 'paneer-momos',
              name: 'Paneer Momos',
              category: 'Momos',
              description: '8 pcs | Steamed',
              rating: 4.7,
              reviews: 522,
              price: 80,
              image: '',
            ),
            quantity: 1,
            size: '8 Pcs',
            spice: 'Medium',
            extras: [],
          ),
        ],
        total: 210,
        status: OrderStatus.delivered,
      ),
      orders: const [
        Order(
          id: 'VC24751236',
          date: 'Today · 07:45 PM',
          items: [
            OrderItem(
              food: MenuItem(
                id: 'paneer-momos',
                name: 'Paneer Momos',
                category: 'Momos',
                description: '8 pcs | Steamed',
                rating: 4.7,
                reviews: 522,
                price: 80,
                image: '',
              ),
              quantity: 1,
              size: '8 Pcs',
              spice: 'Medium',
              extras: [],
            ),
          ],
          total: 210,
          status: OrderStatus.delivered,
        ),
      ],
    ),
  );
}

Widget _wrap(Widget child, {AppStateNotifier? notifier}) {
  return ProviderScope(
    overrides: [
      appConfigProvider.overrideWithValue(
        const AppConfig(useLiveApiOverride: false),
      ),
      appStateProvider.overrideWith((_) => notifier ?? _testNotifier()),
    ],
    child: MaterialApp(
      theme: buildLightTheme(),
      home: child,
    ),
  );
}

void main() {
  testWidgets('Login screen renders Welcome Back and +91 field', (tester) async {
    await tester.pumpWidget(_wrap(const LoginRoute()));
    expect(find.text('Welcome Back! 👋'), findsOneWidget);
    expect(find.text('+91'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('OTP screen renders 6 boxes and numeric keypad', (tester) async {
    await tester.pumpWidget(_wrap(const OtpRoute()));
    expect(find.text('Enter OTP'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    await tester.tap(find.text('2'));
    await tester.pump();
    expect(find.text('2'), findsNWidgets(2));
  });

  testWidgets('Home screen loads and renders categories and popular items', (tester) async {
    await tester.pumpWidget(_wrap(const HomeRoute()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Top Categories'), findsOneWidget);
    expect(find.text('Popular Near You'), findsOneWidget);
    expect(find.text('Paneer Momos'), findsWidgets);
  });

  testWidgets('Empty cart screen renders Explore Menu and Go to Home', (tester) async {
    await tester.pumpWidget(_wrap(const CartRoute()));
    expect(find.text('Your cart is empty!'), findsOneWidget);
    expect(find.text('Explore Menu'), findsOneWidget);
    expect(find.text('Go to Home'), findsOneWidget);
  });

  testWidgets('Cart screen renders items and bill summary', (tester) async {
    const sampleItem = CartItem(
      food: MenuItem(
        id: 'paneer-momos',
        name: 'Paneer Momos',
        category: 'Momos',
        description: '8 pcs | Steamed',
        rating: 4.7,
        reviews: 522,
        price: 80,
        image: '',
      ),
      quantity: 1,
      size: '8 Pcs',
      spice: 'Medium',
      extras: [],
      unitPrice: 110,
    );
    await tester.pumpWidget(_wrap(const CartRoute(), notifier: _testNotifier(cart: [sampleItem])));
    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text('Paneer Momos'), findsOneWidget);
    expect(find.text('Proceed to Checkout'), findsOneWidget);
  });

  testWidgets('Payment, UseCoins, Orders, Rewards, Profile, Support render cleanly', (tester) async {
    await tester.pumpWidget(_wrap(const PaymentRoute()));
    expect(find.text('Google Pay'), findsOneWidget);
    expect(find.text('Secure Payment'), findsOneWidget);

    await tester.pumpWidget(_wrap(const UseCoinsRoute()));
    expect(find.text('Use Reward Coins'), findsOneWidget);
    expect(find.text('Apply Coins'), findsOneWidget);

    await tester.pumpWidget(_wrap(const OrdersRoute()));
    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('Order ID: VC24751236'), findsOneWidget);

    await tester.pumpWidget(_wrap(const RewardsRoute()));
    expect(find.text('Rewards'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);

    await tester.pumpWidget(_wrap(const ProfileRoute()));
    expect(find.text('Rahul Sharma'), findsOneWidget);
    expect(find.text('My Account'), findsOneWidget);

    await tester.pumpWidget(_wrap(const SupportChatRoute()));
    expect(find.text('Support'), findsOneWidget);
    expect(find.text('Start a conversation'), findsOneWidget);
  });
}
