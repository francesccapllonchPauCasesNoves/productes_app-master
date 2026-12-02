import 'package:flutter/material.dart';
import 'package:productes_app/models/products.dart';
import 'package:productes_app/screens/loading_screen.dart';
import 'package:productes_app/services/products_service.dart';
import 'package:productes_app/widgets/widgets.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final productsServide = Provider.of<ProductsService>(context);
    print('BUILD HOMESCREEN -> isLoading: ${productsServide.isLoading} | count: ${productsServide.products.length}');
    if (productsServide.isLoading) return const LoadingScreen();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Productes'),
      ),
      body: ListView.builder(
        itemCount: productsServide.products.length,
        itemBuilder: (BuildContext context, int index) => GestureDetector(
          child: ProductCard(
            product: productsServide.products[index],
          ),      
          onTap: (){
            productsServide.selectedProduct =
              productsServide.products[index].copy();
            Navigator.of(context).pushNamed('product');
          }
        )          
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          productsServide.selectedProduct = Product(
            available: true, 
            name: '', 
            price: 0
          );
          Navigator.of(context).pushNamed('product');
        },
      ),
    );
  }
}
