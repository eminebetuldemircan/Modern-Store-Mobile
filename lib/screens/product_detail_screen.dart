import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import 'cart_screen.dart';
import '../services/product_data_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    if (ApiService.loggedInUserId == null) return;
    try {
      final isFav = await ApiService().checkFavorite(widget.product.productId);
      if (mounted) {
        setState(() => _isFavorite = isFav);
      }
    } catch (e) {}
  }

  Future<void> _toggleFavorite() async {
    if (ApiService.loggedInUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Favorilere eklemek için giriş yapın.")));
      return;
    }

    try {
      if (_isFavorite) {
        final success = await ApiService().removeFromFavorites(widget.product.productId);
        if (success) setState(() => _isFavorite = false);
      } else {
        final success = await ApiService().addToFavorites(widget.product.productId);
        if (success) setState(() => _isFavorite = true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Ürün Detayı'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : Colors.black,
            ),
            onPressed: _toggleFavorite,
          ),
          IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () {
             Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen()));
          }),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Resim Alanı
            Container(
              height: 350,
              width: double.infinity,
              color: Colors.grey[100],
              child: widget.product.imageUrl.isNotEmpty
                  ? Image.network(widget.product.imageUrl, fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 80, color: Colors.grey))
                  : const Icon(Icons.image, size: 80, color: Colors.grey),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // Başlık
                  Text(
                    widget.product.productName,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  
                  // Yıldızlar
                  Row(
                    children: [
                      Icon(Icons.star, color: Theme.of(context).primaryColor, size: 16),
                      Icon(Icons.star, color: Theme.of(context).primaryColor, size: 16),
                      Icon(Icons.star, color: Theme.of(context).primaryColor, size: 16),
                      Icon(Icons.star_half, color: Theme.of(context).primaryColor, size: 16),
                      const Icon(Icons.star_border, color: Colors.grey, size: 16),
                      const SizedBox(width: 10),
                      const Text("(50 Değerlendirme)", style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Fiyat
                  Text(
                    "₺${widget.product.price.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Açıklama
                  Text(
                    widget.product.description.isNotEmpty ? widget.product.description : "Bu ürün için açıklama bulunmamaktadır.",
                    style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Sepete Ekle Butonu
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)), // Köşesiz buton (html tarzı)
                      ),
                      onPressed: () async {
                        final success = await ApiService().addToCart(
                          widget.product.productId, 
                          widget.product.price, 
                          1, 
                          productName: widget.product.productName, 
                          imageUrl: widget.product.imageUrl
                        );
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${widget.product.productName} sepete eklendi!')),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Hata: Sepete eklenemedi!')),
                          );
                        }
                      },
                      icon: const Icon(Icons.shopping_cart, color: Colors.black),
                      label: const Text(
                        "Sepete Ekle",
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Paylaş
                  Row(
                    children: [
                      const Text("Paylaş:", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 15),
                      Icon(Icons.facebook, color: Colors.grey[700]),
                      const SizedBox(width: 10),
                      Icon(Icons.share, color: Colors.grey[700]),
                    ],
                  ),
                ],
              ),
            ),
            
            // Tablar (Basit versiyon)
            const Divider(thickness: 2),
            DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  TabBar(
                    labelColor: Colors.black,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: Theme.of(context).primaryColor,
                    tabs: const [
                      Tab(text: "Açıklama"),
                      Tab(text: "Bilgi"),
                      Tab(text: "Yorumlar (0)"),
                    ],
                  ),
                  SizedBox(
                    height: 250,
                    child: TabBarView(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Ürün Hakkında Detaylı Bilgi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              const SizedBox(height: 15),
                              Text(
                                ProductDataService.getDescription(widget.product.productName, widget.product.description),
                                style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Teknik Özellikler", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              const SizedBox(height: 15),
                              Expanded(
                                child: ListView(
                                  children: ProductDataService.getTechnicalInfo(widget.product.productName).map((info) {
                                    final key = info.keys.first;
                                    final value = info.values.first;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                                      child: Row(
                                        children: [
                                          Text("$key:", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                          const SizedBox(width: 10),
                                          Text(value, style: const TextStyle(color: Colors.black87)),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.chat_bubble_outline, size: 50, color: Colors.grey),
                                SizedBox(height: 10),
                                Text("Henüz yorum yapılmamış.", style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
