import 'package:customer_app/data/models/category.dart';
import 'package:customer_app/data/models/coupon.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/menu_item.dart';

class CatalogResult {
  const CatalogResult({
    required this.categories,
    required this.menuItems,
    required this.offers,
    this.restaurant,
  });

  final List<Category> categories;
  final List<MenuItem> menuItems;
  final List<Coupon> offers;
  final RestaurantProfileDto? restaurant;
}

abstract class CatalogRepository {
  Future<CatalogResult> getCatalog({String? username});
  Future<RestaurantProfileDto?> getRestaurant(String username);
  Future<MenuItem?> getItem(String id);
  Future<List<MenuItem>> searchItems(String query);
}
