
import 'package:flutter/material.dart';
import 'package:productes_app/models/products.dart';

class ProductsService extends ChangeNotifier{
  final String _baseurl = 'device-streaming-600a076e-default-rtdb.firebaseio.com';
  final List<Product> products = [];
  

}