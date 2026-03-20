import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'api/auth_api.dart';
import 'api/catalog_api.dart';
import 'api/projects_api.dart';
import 'api/user_api.dart';
import 'api/wishlist_api.dart';
import 'data/mock_data.dart';
import 'models/product.dart';
import 'repositories/auth_repository.dart';
import 'repositories/product_repository.dart';
import 'repositories/projects_repository.dart';
import 'repositories/user_repository.dart';
import 'repositories/wishlist_repository.dart';
import 'screens/ar_hub_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/profile_screen.dart';
import 'state/auth_provider.dart';
import 'state/projects_provider.dart';
import 'state/user_provider.dart';
import 'state/wishlist_provider.dart';
import 'screens/auth/login_screen.dart';

void main() => runApp(const ARMarketplaceApp());

class ARMarketplaceApp extends StatelessWidget {  
  const ARMarketplaceApp({super.key});  

  @override 
  Widget build(BuildContext context) {  
    final authRepository = AuthRepository(HttpAuthApi());

    final wishlistRepository = WishlistRepository(
      _InMemoryWishlistApi(),
    );
    final projectsRepository = ProjectsRepository(
      _InMemoryProjectsApi(),
    );
    final userRepository = UserRepository(
      _MockUserApi(),
    );
    final productRepository = ProductRepository(
      HttpCatalogApi(), 
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => WishlistProvider(wishlistRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ProjectsProvider(projectsRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProvider(userRepository),
        ),
        Provider(
          create: (_) => productRepository,
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.blue,
        ),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (auth.isAuthenticated) {
              return const MainNavigation();
            }
            return const LoginScreen();
          },
         ),
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;
  final _pages = [
    const CatalogScreen(),
    const CartScreen(),
    const ARHubScreen(),
    const MessagesScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: "Каталог"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Корзина"),
          BottomNavigationBarItem(icon: Icon(Icons.view_in_ar, size: 30), label: "AR Режим"),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: "Чаты"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Профиль"),
        ],
      ),
    );
  }
}


class _MockCatalogApi implements CatalogApi {
  @override
  Future<List<Product>> getProducts() async {
    return MockData.products;
  }
}

class _InMemoryWishlistApi implements WishlistApi {
  final List<Product> _items = [];

  @override
  Future<void> addToWishlist(Product product) async {
    if (_items.any((p) => p.id == product.id)) return;
    _items.add(product);
  }

  @override
  Future<List<Product>> getWishlist() async {
    return List.unmodifiable(_items);
  }

  @override
  Future<void> removeFromWishlist(String productId) async {
    _items.removeWhere((p) => p.id == productId);
  }
}

class _InMemoryProjectsApi implements ProjectsApi {
  final List<Map<String, dynamic>> _projects = [];
  int _counter = 0;

  @override
  Future<Map<String, dynamic>> createProject(
    Map<String, dynamic> payload,
  ) async {
    final project = {
      'id': (++_counter).toString(),
      ...payload,
    };
    _projects.add(project);
    return project;
  }

  @override
  Future<void> deleteProject(String id) async {
    _projects.removeWhere((p) => p['id'] == id);
  }

  @override
  Future<List<Map<String, dynamic>>> getProjects() async {
    return List.unmodifiable(_projects);
  }

  @override
  Future<Map<String, dynamic>> updateProject(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final index = _projects.indexWhere((p) => p['id'] == id);
    if (index == -1) {
      throw ArgumentError('Project with id=$id not found');
    }
    final updated = {..._projects[index], ...payload};
    _projects[index] = updated;
    return updated;
  }
}

class _MockUserApi implements UserApi {
  Map<String, dynamic> _profile = {
    'name': MockData.currentUser['name'],
    'since': MockData.currentUser['since'],
    'sellerRating': MockData.currentUser['sellerRating'],
    'buyerRating': MockData.currentUser['buyerRating'],
    'closedDeals': MockData.currentUser['closedDeals'],
    'addresses': MockData.currentUser['addresses'],
    'orders': MockData.currentUser['orders'],
  };

  @override
  Future<Map<String, dynamic>> getProfile() async {
    return Map<String, dynamic>.from(_profile);
  }

  @override
  Future<void> updateProfile(Map<String, dynamic> payload) async {
    _profile = {..._profile, ...payload};
  }

  @override
  Future<List<Map<String, dynamic>>> getAddresses() async {
    final raw = (_profile['addresses'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    return raw.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future<void> addAddress(Map<String, dynamic> address) async {
    final current = (_profile['addresses'] as List<dynamic>? ?? []).toList();
    current.add(address);
    _profile = {..._profile, 'addresses': current};
  }

  @override
  Future<void> removeAddress(String id) async {
    final current = (_profile['addresses'] as List<dynamic>? ?? []).toList();
    current.removeWhere((element) {
      if (element is Map && element.containsKey('id')) {
        return element['id'] == id;
      }
      return false;
    });
    _profile = {..._profile, 'addresses': current};
  }

  @override
  Future<List<Map<String, dynamic>>> getOrders() async {
    final raw = (_profile['orders'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    return raw.map((e) => Map<String, dynamic>.from(e)).toList();
  }
}




