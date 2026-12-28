import 'package:customer_app/data/models/category.dart';
import 'package:customer_app/data/models/coupon.dart';
import 'package:customer_app/data/models/customer_api_models.dart';
import 'package:customer_app/data/models/menu_item.dart';
import 'package:customer_app/data/repositories/catalog_repository.dart';

class CatalogRepositoryMock implements CatalogRepository {
  @override
  Future<CatalogResult> getCatalog({String? username}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return const CatalogResult(
      categories: [
        Category(id: 'momos', name: 'Momos', itemCount: 12, emoji: '🥟'),
        Category(id: 'cheela', name: 'Cheela', itemCount: 8, emoji: '🥞'),
        Category(id: 'pav-bhaji', name: 'Pav Bhaji', itemCount: 6, emoji: '🍛'),
        Category(id: 'manchurian', name: 'Manchurian', itemCount: 10, emoji: '🥘'),
        Category(id: 'drinks', name: 'Drinks', itemCount: 9, emoji: '🥤'),
        Category(id: 'combos', name: 'Combos', itemCount: 11, emoji: '🍱'),
        Category(id: 'sides', name: 'Sides', itemCount: 7, emoji: '🍟'),
        Category(id: 'desserts', name: 'Desserts', itemCount: 5, emoji: '🧁'),
      ],
      menuItems: [
        MenuItem(
          id: 'veg-momos',
          name: 'Veg Momos',
          category: 'Momos',
          description: '8 pcs | Steamed',
          rating: 4.6,
          reviews: 342,
          price: 60,
          image: 'https://images.unsplash.com/photo-1626776876729-bab4369a5a33?auto=format&fit=crop&w=400&q=80',
        ),
        MenuItem(
          id: 'paneer-momos',
          name: 'Paneer Momos',
          category: 'Momos',
          description: '8 pcs | Steamed',
          rating: 4.7,
          reviews: 522,
          price: 80,
          image: 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=400&q=80',
        ),
        MenuItem(
          id: 'soyabean-momos',
          name: 'Soyabean Momos',
          category: 'Momos',
          description: '8 pcs | Steamed',
          rating: 4.6,
          reviews: 258,
          price: 70,
          image: 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?auto=format&fit=crop&w=400&q=80',
        ),
        MenuItem(
          id: 'veg-tandoori-momos',
          name: 'Veg Tandoori Momos',
          category: 'Momos',
          description: '8 pcs | Tandoori',
          rating: 4.6,
          reviews: 199,
          price: 70,
          image: 'https://images.unsplash.com/photo-1601050690597-df0568f70950?auto=format&fit=crop&w=400&q=80',
        ),
        MenuItem(
          id: 'tandoori-momos',
          name: 'Paneer Tandoori Momos',
          category: 'Momos',
          description: '8 pcs | Tandoori',
          rating: 4.6,
          reviews: 312,
          price: 90,
          image: 'https://images.unsplash.com/photo-1601050690597-df0568f70950?auto=format&fit=crop&w=400&q=80',
        ),
        MenuItem(
          id: 'cheese-paneer-momos',
          name: 'Cheese Paneer Momos',
          category: 'Momos',
          description: '8 pcs | Steamed',
          rating: 4.7,
          reviews: 221,
          price: 100,
          image: 'https://images.unsplash.com/photo-1625220194771-7ebdea0b70b9?auto=format&fit=crop&w=400&q=80',
        ),
        MenuItem(
          id: 'kukkure-momos',
          name: 'Paneer Kurkure Momos',
          category: 'Momos',
          description: '8 pcs | Fried',
          rating: 4.5,
          reviews: 199,
          price: 90,
          image: 'https://images.unsplash.com/photo-1610057099431-d73a1c9d2f2f?auto=format&fit=crop&w=400&q=80',
        ),
        MenuItem(
          id: 'cheela',
          name: 'Paneer Cheela',
          category: 'Cheela',
          description: '1 Plate | Stuffed',
          rating: 4.5,
          reviews: 190,
          price: 70,
          image: 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?auto=format&fit=crop&w=400&q=80',
        ),
        MenuItem(
          id: 'pav-bhaji',
          name: 'Pav Bhaji',
          category: 'Pav Bhaji',
          description: '1 Plate | Special',
          rating: 4.7,
          reviews: 269,
          price: 80,
          image: 'https://images.unsplash.com/photo-1606491956689-2ea866880c84?auto=format&fit=crop&w=400&q=80',
        ),
        MenuItem(
          id: 'veg-noodles',
          name: 'Veg Schezwan Noodles',
          category: 'Manchurian',
          description: '1 Plate | Wok Tossed',
          rating: 4.6,
          reviews: 214,
          price: 120,
          image: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=400&q=80',
        ),
        MenuItem(
          id: 'cold-coffee',
          name: 'Cold Coffee',
          category: 'Drinks',
          description: '1 Glass | Chilled',
          rating: 4.6,
          reviews: 168,
          price: 50,
          image: 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=400&q=80',
        ),
      ],
      offers: [
        Coupon(id: 'offer1', title: 'FLAT 20% OFF', subtitle: 'On orders above ₹199', code: 'VAISH20', color: '#FFE4D2', emoji: '🥘'),
        Coupon(id: 'offer2', title: 'FREE DELIVERY', subtitle: 'On orders above ₹199', code: 'FREE99', color: '#DDF6E7', emoji: '🛵'),
        Coupon(id: 'offer3', title: '₹50 OFF', subtitle: 'On first order', code: 'WELCOME50', color: '#FFE3E8', emoji: '🎁'),
      ],
    );
  }

  @override
  Future<RestaurantProfileDto?> getRestaurant(String username) async => null;

  @override
  Future<MenuItem?> getItem(String id) async {
    await Future.delayed(const Duration(milliseconds: 120));
    final catalog = await getCatalog();
    return catalog.menuItems.where((item) => item.id == id).firstOrNull;
  }

  @override
  Future<List<MenuItem>> searchItems(String query) async {
    if (query.trim().length < 2) return const [];
    await Future.delayed(const Duration(milliseconds: 150));
    final catalog = await getCatalog();
    final q = query.toLowerCase();
    return catalog.menuItems
        .where((item) =>
            item.name.toLowerCase().contains(q) ||
            item.category.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q))
        .toList();
  }
}
