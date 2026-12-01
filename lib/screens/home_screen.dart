import 'package:flutter/material.dart';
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
    if (productsServide.isLoading) return LoadingScreen();

    return Scaffold(
      appBar: AppBar(
        title: Text('Productes'),
      ),
      body: ListView.builder(
          itemCount: productsServide.products.length,
          itemBuilder: (BuildContext context, int index) => 
                  ProductCard(
                    product: productsServide.products[index],
                  ),
              ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {},
      ),
    );
  }
}
