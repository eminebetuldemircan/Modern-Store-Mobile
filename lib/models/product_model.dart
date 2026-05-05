class ProductModel {
  final int productId;
  final String productName;
  final String description;
  final double price;
  final int stock;
  final String imageUrl;
  final int categoryId;

  ProductModel({
    required this.productId,
    required this.productName,
    required this.description,
    required this.price,
    required this.stock,
    required this.imageUrl,
    required this.categoryId,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      productId: json['productId'] ?? json['ProductId'] ?? 0,
      productName: json['productName'] ?? json['ProductName'] ?? '',
      description: json['description'] ?? json['Description'] ?? '',
      price: (json['price'] ?? json['Price'] ?? 0.0).toDouble(),
      stock: json['stock'] ?? json['Stock'] ?? 0,
      imageUrl: json['imageUrl'] ?? json['ImageUrl'] ?? '',
      categoryId: json['categoryId'] ?? json['CategoryId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'description': description,
      'price': price,
      'stock': stock,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
    };
  }
}
