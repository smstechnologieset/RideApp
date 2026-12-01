import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ride_app/core/state/food_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await FoodStore.instance.initialize();
    await FoodStore.instance.reset();
  });

  test('placing an order clears the cart and reset removes demo food data',
      () async {
    final store = FoodStore.instance;
    final restaurant = foodRestaurants.first;
    final dish = restaurant.dishes.first;
    await store.add(restaurant.id, dish, 2, '');

    final order = await store.place(method: 'Chapa');
    expect(order.method, 'Chapa');
    expect(store.orders, hasLength(1));
    expect(store.cart, isEmpty);
    expect(store.restaurantId, isNull);

    await store.reset();
    expect(store.orders, isEmpty);
    expect(store.cart, isEmpty);
    expect(store.favorites, isEmpty);
  });

  test('a saved order with a retired payment method loads as Cash', () async {
    final restaurant = foodRestaurants.first;
    final dish = restaurant.dishes.first;
    SharedPreferences.setMockInitialValues({
      FoodStore.storageKey: jsonEncode({
        'orders': [
          {
            'id': 'FOOD-LEGACY',
            'restaurant': restaurant.id,
            'lines': [
              {'dish': dish.id, 'qty': 1, 'note': ''},
            ],
            'address': 'Bole Bulbula, Addis Ababa',
            'method': 'Telebirr',
            'subtotal': dish.price,
            'discount': 0,
            'service': 0,
            'delivery': restaurant.fee,
            'date': DateTime.now().toIso8601String(),
            'stage': 5,
            'rating': 5,
          },
        ],
      }),
    });

    final store = FoodStore();
    await store.initialize();
    expect(store.orders.single.method, 'Cash');
    expect(store.orders.single.isDelivered, isTrue);
  });
}
