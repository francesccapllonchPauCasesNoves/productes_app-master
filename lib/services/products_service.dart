import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:productes_app/models/products.dart';
import 'package:http/http.dart' as http;

class ProductsService extends ChangeNotifier {
  final String _baseurl =
      'device-streaming-600a076e-default-rtdb.firebaseio.com';
  final List<Product> products = [];

  bool isLoading = true;
  String? errorMessage;

  Product? selectedProduct;

  ProductsService() {
    this.loadProducts();
  }

  Future<void> loadProducts() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.https(_baseurl, 'products.json');
      final resp = await http.get(url);

      final Map<String, dynamic> productsMap = json.decode(resp.body);

      if (resp.statusCode != 200) {
        throw Exception('HTTP ${resp.statusCode}');
      }

            
      final loadedProducts = productsMap.entries.map((entry) {
        final product = Product.fromMap(entry.value as Map<String, dynamic>);
        product.id = entry.key;
        return product;
      }).toList();

      products
        ..clear()
        ..addAll(loadedProducts);
    print('BODY FIREBASE: ${resp.body}');
    print('TOTAL PRODUCTES CARREGATS: ${products.length}');
    } catch (e) {
      print('ERROR carregant productes: $e');
      errorMessage = 'No s\'han pogut carregar els productes. Torna-ho a provar.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
     
  }

  void updateSelectedProductImage(String path) {
    if (selectedProduct == null) return;
    selectedProduct!.picture = path;
    notifyListeners();
  }
}
