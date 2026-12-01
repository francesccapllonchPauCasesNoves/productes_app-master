
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:productes_app/models/products.dart';
import 'package:http/http.dart' as http;

class ProductsService extends ChangeNotifier{
  final String _baseurl = 'device-streaming-600a076e-default-rtdb.firebaseio.com';
  final List<Product> products = [];
  
  ProductsService(){
    this.loadProducts();
  }


  Future loadProducts() async{
    final url = Uri.https(_baseurl, 'products.json');
    final resp = await http.get(url);

    final Map<String, dynamic> productsMap = json.decode(resp.body);
    print(productsMap);

    productsMap.forEach((key, value) {
      final tempProduct = Product.fromMap(value);
      tempProduct.id = key;
      products.add(tempProduct);
      print(products[0].name);
    });
  }
}