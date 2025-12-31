import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/producet_list_model.dart';
import '../models/product_details_model.dart';

class ProductController extends ChangeNotifier {
  List<GetAllProductModel> _products = [];
  bool _loading = false;

  List<GetAllProductModel> get products => _products;
  bool get loading => _loading;

  Future<void> getProductListAPIFunction() async {
    _loading = true;
    notifyListeners();

    try {
      final url = Uri.parse('https://fakestoreapi.com/products');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        _products = data.map((json) => GetAllProductModel.fromJson(json)).toList();
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // Product details
  List<GetAllProductDetailsModel> _productDetailsList = [];
  bool isDetailsLoad = false;

  List<GetAllProductDetailsModel> get productDetailsList => _productDetailsList;

  Future<void> getProductDetailsListAPIFunction(int productId) async {
    isDetailsLoad = true;
    notifyListeners();

    try {
      final url = Uri.parse('https://fakestoreapi.com/products/$productId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final productData = json.decode(response.body);
        _productDetailsList = [
          GetAllProductDetailsModel.fromJson(productData),
        ];
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: $e');
    } finally {
      isDetailsLoad = false;
      notifyListeners();
    }
  }
}
