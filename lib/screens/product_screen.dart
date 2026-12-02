import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:productes_app/models/products.dart';
import 'package:productes_app/providers/product_form_provider.dart';
import 'package:productes_app/services/services.dart';
import 'package:provider/provider.dart';
import 'package:productes_app/widgets/widgets.dart';

import '../ui/input_decorations.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final productsService = Provider.of<ProductsService>(context);

    return ChangeNotifierProvider(
      create: (_) => ProductFormProvider(productsService.selectedProduct),
      child: _productsScreenBody(productsService: productsService));
  }
}

class _productsScreenBody extends StatelessWidget {
  const _productsScreenBody({
    Key? key,
    required this.productsService,
  }) : super(key: key);

  final ProductsService productsService;
  @override
  Widget build(BuildContext context) {
  final productForm = Provider.of<ProductFormProvider>(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                ProductImage(url: productsService.selectedProduct.picture),
                Positioned(
                  top: 60,
                  left: 20,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),
                ),
                Positioned(
                  top: 60,
                  right: 20,
                  child: IconButton(
                    onPressed: () async {
                      //TODO: Implementar funcionalitat de cercar imatge de la galeria
                      final ImagePicker _picker = ImagePicker();
    
                      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    
                      if(photo == null){
                        print('Fora imatge');
                      }else {
                        print('Tenim imatge '+photo.path);
                        final productsService = Provider.of<ProductsService>(context, listen: false);
                        productsService.updateSelectedProductImage(photo.path);
                      }
                    },
                    icon: const Icon(
                      Icons.camera_alt_outlined,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            _ProductForm(),
            const SizedBox(
              height: 100,
            )
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.save_outlined),
        onPressed:
          productsService.isSaving
          ? null
          : () async{
            if(!productForm.isValidForm()) return;

            final String? imageUrl = await productsService.uploadImage();
            if(imageUrl != null) productForm.tempProduct.picture = imageUrl;

            await productsService.saveOrCreateProduct(productForm.tempProduct);

            if(context.mounted)Navigator.of(context).pop();
          }       
      ),
    );
  }
  
}

class _ProductForm extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final productForm = Provider.of<ProductFormProvider>(context);
    final tempProduct = productForm.tempProduct;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20),
        width: double.infinity,
        decoration: _buildBoxDecoration(),
        child: Form(
          key: productForm.formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              SizedBox(height: 10),
              TextFormField(
                initialValue: tempProduct.name,
                onChanged: (value) => tempProduct.name = value,
                validator: ((value) {
                  if(value == null || value.length < 1) return 'Nom obligatori';
                }),
                decoration: InputDecorations.authInputDecoration(
                    hintText: 'Nom del producte', labelText: 'Nom:'),
              ),
              SizedBox(height: 30),
              TextFormField(
                initialValue: '${tempProduct.price}',
                onChanged: (value) {
                if(double.tryParse(value) == null){
                  tempProduct.price = 0;
                }else{
                  tempProduct.price = double.parse(value);
                }},
                validator: ((value) {
                  if(value == null || value.isEmpty) return 'Nom obligatori';
                }),
                keyboardType: TextInputType.number,
                decoration: InputDecorations.authInputDecoration(
                    hintText: '99€', labelText: 'Preu:'),
              ),
              SizedBox(height: 30),
              SwitchListTile.adaptive(
                value: tempProduct.available,
                title: const Text('Disponible'),
                activeColor: Colors.indigo,
                onChanged: productForm.updateAvaliability,
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildBoxDecoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomRight: Radius.circular(25),
          bottomLeft: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              offset: const Offset(0, 5),
              blurRadius: 5),
        ],
      );

  
}
