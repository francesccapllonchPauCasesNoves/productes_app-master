import 'dart:io';

import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  final String? url;
  const ProductImage({Key? key, this.url}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(right: 10, left: 10, top: 10),
      child: Container(
        decoration: _buildBoxDecoration(),
        width: double.infinity,
        height: 450,
        child: Opacity(
          opacity: 0.99,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25), topRight: Radius.circular(25)),
            child: getImage(url),
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildBoxDecoration() => const BoxDecoration(
  color: Colors.red,
  borderRadius: BorderRadius.only(
      topLeft: Radius.circular(25), topRight: Radius.circular(25)),
  boxShadow: [
    BoxShadow(
      color: Colors.black12,
      blurRadius: 10,
      offset: Offset(0, 5),
    )
  ]);

  Widget getImage(String? picture){
    if(picture == null){
      return const Image(image: AssetImage('assets/no-image.png'));
    }
    if(picture.startsWith('http')){
      return FadeInImage(placeholder: const AssetImage('assets/jar-loading.gif'), image: NetworkImage(picture));
    }
    return Image.file(File(picture),fit: BoxFit.cover,);
  }
}


