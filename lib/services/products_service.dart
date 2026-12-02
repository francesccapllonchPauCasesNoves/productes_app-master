import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:productes_app/models/products.dart';
import 'package:http/http.dart' as http;

class ProductsService extends ChangeNotifier {
  final String _baseurl =
      'device-streaming-600a076e-default-rtdb.firebaseio.com';
  final List<Product> products = [];
  late Product selectedProduct;
  File? newPicture;

  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;


  ProductsService() {
    loadProducts();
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

  Future saveOrCreateProduct(Product product)async{
    isSaving = true;
    notifyListeners();

    if(product.id == null){
      await createProduct(product);
    }else{
      await updateProduct(product);
    }
    isSaving = false;
    notifyListeners();
  }

  void updateSelectedProductImage(String path) {
    if (selectedProduct == null) return;
    newPicture = File.fromUri(Uri(path: path));
    selectedProduct!.picture = path;
    notifyListeners();
  }

  Future<String> updateProduct(Product product)async{
    final url = Uri.https(_baseurl, 'products/${product.id}.json');
    final resp = await http.put(url, body: product.toJson());
    final decodedData = resp.body;
    print(decodedData);

    //actualitzar llista Productes
    final index = this.products.indexWhere((element) => element.id == product.id);
    this.products[index] =product;

    return product.id!;
  }

  Future<String> createProduct(Product product)async{
    final url = Uri.https(_baseurl, 'products.json');
    final resp = await http.post(url, body: product.toJson());
    final Map<String, dynamic> decodedData = json.decode(resp.body);
    product.id = decodedData["name"];

    //actualitzar llista Productes

    final index = this.products.indexWhere((element) => element.id == product.id);
    this.products.add(product);

    notifyListeners();

    return product.id!;
  }


  Future<String?> uploadImage() async {
    if (newPicture == null) return null;

    isSaving = true;
    notifyListeners();

    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/z77kmxdi/image/upload?upload_preset=exemple_foto',
    );

    final imageUploadRequest = http.MultipartRequest('POST', url);
    final file = await http.MultipartFile.fromPath('file', newPicture!.path);

    imageUploadRequest.files.add(file);

    final streamResponse = await imageUploadRequest.send();
    final resp = await http.Response.fromStream(streamResponse);

    if (resp.statusCode != 200 && resp.statusCode != 201) {
      print('Error pujant imatge a Cloudinary: ${resp.body}');
      isSaving = false;
      notifyListeners();
      return null;
    }

    newPicture = null;
    final decodedData = json.decode(resp.body);
    return decodedData['secure_url'];
  }
}
