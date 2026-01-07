import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';

import '../models/producet_list_model.dart';

class ProductController extends ChangeNotifier {
  ProductController() {
    loadCartFromHive();
  }

  // products
  List<GetAllProductModel> _products = [];
  List<GetAllProductModel> _filteredProducts = [];
  bool _loading = false;
  bool _isSearching = false;
  List<GetAllProductModel> get products => _isSearching ? _filteredProducts : _products;

  List<GetAllProductModel> get displayProducts => _isSearching ? _filteredProducts : _products;
  bool get loading => _loading;
  bool get isDisplayListEmpty => displayProducts.isEmpty;
  Future<void> getProductListAPIFunction() async {
    _loading = true;
    notifyListeners();

    try {
      final url = Uri.parse('https://fakestoreapi.com/products');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        _products = data.map((json) => GetAllProductModel.fromJson(json)).toList();
        _filteredProducts = [];
        _isSearching = false;
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void resetSorting() {
    _filteredProducts = [];
    _isSearching = false;
    notifyListeners();
  }

  void sortByLowPrice() {
    _isSearching = true;
    _filteredProducts = List.from(products)
      ..sort(
        (a, b) => (a.price ?? 0).compareTo(b.price ?? 0),
      );
    notifyListeners();
  }

  void sortByHighPrice() {
    _isSearching = true;
    _filteredProducts = List.from(products)
      ..sort(
        (a, b) => (b.price ?? 0).compareTo(a.price ?? 0),
      );
    notifyListeners();
  }

  void searchProducts(String query) {
    if (query.isEmpty) {
      _filteredProducts = [];
      _isSearching = false;
    } else {
      _isSearching = true;
      final results = _products
          .where(
            (product) => product.title!.toLowerCase().contains(
                  query.toLowerCase(),
                ),
          )
          .toList();

      _filteredProducts = results;
    }
    notifyListeners();
  }

  final List<CartItem> _cartItems = [];
  final Box _cartBox = Hive.box('cartBox');

  List<CartItem> get cartItems => _cartItems;

  void loadCartFromHive() {
    final List list = _cartBox.get(
      'cartItems',
      defaultValue: [],
    );

    _cartItems.clear();

    for (var item in list) {
      _cartItems.add(
        CartItem(
          product: GetAllProductModel(
            id: item['id'],
            title: item['title'],
            price: item['price'],
            image: item['image'],
          ),
          quantity: item['quantity'],
        ),
      );
    }

    notifyListeners();
  }

  void _saveCartToHive() {
    final List<Map<String, dynamic>> data = _cartItems
        .map(
          (item) => {
            'id': item.product.id,
            'title': item.product.title,
            'price': item.product.price,
            'image': item.product.image,
            'quantity': item.quantity,
          },
        )
        .toList();

    _cartBox.put('cartItems', data);
  }

  int get cartCount {
    int count = 0;
    for (var item in _cartItems) {
      count += item.quantity;
    }
    return count;
  }

  void addToCart(GetAllProductModel product) {
    final index = _cartItems.indexWhere((e) => e.product.id == product.id);

    if (index >= 0) {
      _cartItems[index].quantity++;
    } else {
      _cartItems.add(CartItem(product: product));
    }

    _saveCartToHive();
    notifyListeners();
  }

  void increaseQty(CartItem item) {
    item.quantity++;
    _saveCartToHive();
    notifyListeners();
  }

  void decreaseQty(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _cartItems.remove(item);
    }

    _saveCartToHive();
    notifyListeners();
  }

  double get totalPrice {
    double total = 0;
    for (var item in _cartItems) {
      total += (item.product.price ?? 0) * item.quantity;
    }
    return total;
  }
}

class CartItem {
  final GetAllProductModel product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });
}
