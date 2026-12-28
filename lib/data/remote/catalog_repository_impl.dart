import 'package:customer_app/core/config/app_config.dart';
import 'package:customer_app/core/network/customer_api_client.dart';
import 'package:customer_app/data/models/category.dart';
import 'package:customer_app/data/models/coupon.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/menu_item.dart';
import 'package:customer_app/data/repositories/catalog_repository.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({
    required this.apiClient,
    required this.config,
  });

  final CustomerApiClient apiClient;
  final AppConfig config;

  CatalogResult? _cached;

  static const _defaultOffers = <Coupon>[
    Coupon(
      id: 'offer1',
      title: 'FLAT 20% OFF',
      subtitle: 'On orders above ₹199',
      code: 'VAISH20',
      color: '#FFE4D2',
      emoji: '🥘',
    ),
    Coupon(
      id: 'offer2',
      title: 'FREE DELIVERY',
      subtitle: 'On orders above ₹299',
      code: 'FREE99',
      color: '#DDF6E7',
      emoji: '🛵',
    ),
  ];

  static String _emojiForCategory(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('momo')) return '🥟';
    if (lower.contains('cheela')) return '🥞';
    if (lower.contains('pav')) return '🍛';
    if (lower.contains('manchurian') || lower.contains('noodle')) return '🥘';
    if (lower.contains('drink') ||
        lower.contains('coffee') ||
        lower.contains('tea') ||
        lower.contains('beverage') ||
        lower.contains('shake')) {
      return '🥤';
    }
    if (lower.contains('combo')) return '🍱';
    if (lower.contains('side') || lower.contains('snack')) return '🍟';
    if (lower.contains('dessert') || lower.contains('sweet')) return '🧁';
    return '🍽️';
  }

  @override
  Future<RestaurantProfileDto?> getRestaurant(String username) async {
    return apiClient.getRestaurant(username);
  }

  @override
  Future<CatalogResult> getCatalog({String? username}) async {
    final targetUsername = username ?? config.restaurantUsername;
    final results = await Future.wait([
      apiClient.getRestaurant(targetUsername),
      apiClient.getRestaurantMenu(targetUsername),
    ]);
    final restaurant = results[0] as RestaurantProfileDto;
    final menuRes = results[1] as RestaurantMenuResponseDto;

    final sortedCats = [...menuRes.menu.categories]
        .where((c) => c.isActive)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final catNameById = <String, String>{
      for (final c in sortedCats) c.id: c.name,
    };

    final activeItems = menuRes.menu.items
        .where((i) => i.isActive)
        .toList(growable: false);

    final countByCat = <String, int>{};
    for (final item in activeItems) {
      countByCat[item.categoryId] = (countByCat[item.categoryId] ?? 0) + 1;
    }

    final categories = sortedCats
        .map(
          (c) => Category(
            id: c.id,
            name: c.name,
            itemCount: countByCat[c.id] ?? 0,
            emoji: _emojiForCategory(c.name),
          ),
        )
        .toList(growable: false);

    final items = activeItems
        .map(
          (i) => MenuItem.fromApi(
            i,
            categoryName: catNameById[i.categoryId] ?? 'Menu',
          ),
        )
        .toList(growable: false);

    final result = CatalogResult(
      categories: categories,
      menuItems: items,
      offers: _defaultOffers,
      restaurant: restaurant,
    );
    _cached = result;
    return result;
  }

  @override
  Future<MenuItem?> getItem(String id) async {
    final cached = _cached;
    if (cached != null) {
      for (final item in cached.menuItems) {
        if (item.id == id) return item;
      }
    }
    final catalog = await getCatalog();
    for (final item in catalog.menuItems) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<MenuItem>> searchItems(String query) async {
    if (query.trim().length < 2) return const [];
    final catalog = _cached ?? await getCatalog();
    final q = query.toLowerCase();
    return catalog.menuItems
        .where(
          (item) =>
              item.name.toLowerCase().contains(q) ||
              item.category.toLowerCase().contains(q) ||
              item.description.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }
}
