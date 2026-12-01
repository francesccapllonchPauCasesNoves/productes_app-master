import 'dart:convert';
import 'dart:ffi';

class Product {
    final bool available;
    final String name;
    String? picture;
    final double price;

    String? id;

    Product({
        required this.available,
        required this.name,
        this.picture,
        required this.price,
    });

    factory Product.fromJson(String str) => Product.fromMap(json.decode(str));

    String toJson() => json.encode(toMap());

    factory Product.fromMap(Map<String, dynamic> json) => Product(
        available: json["available"] ?? false,
        name: json["name"] ?? 'No nom',
        picture: json["picture"],
        price: (json["price"] ?? 0).toDouble(),
    );

    Map<String, dynamic> toMap() => {
        "available": available,
        "name": name,
        "picture": picture,
        "price": price,
    };
}
