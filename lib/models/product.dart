class Product {
  final String title;
  final String image;
  final double price;
  final String description;

  Product(
      {required this.title,
      required this.image,
      required this.price,
      required this.description});

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      title: json['title'] as String? ?? 'No title',
      image: json['image'] as String? ?? '',
      price: (json['price'] is int)
          ? (json['price'] as int).toDouble()
          : (json['price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
    );
  }
}
