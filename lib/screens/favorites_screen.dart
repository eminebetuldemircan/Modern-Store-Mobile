import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';
import 'login_screen.dart';
import '../services/favorites_manager.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<dynamic> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    FavoritesManager().addListener(_onFavoritesChanged);
    loadFavorites();
  }

  @override
  void dispose() {
    FavoritesManager().removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    if (mounted) {
      loadFavorites();
    }
  }

  Future<void> loadFavorites() async {
    if (ApiService.loggedInUserId == null) {
      setState(() {
        _isLoading = false;
        _favorites = [];
      });
      return;
    }

    setState(() => _isLoading = true);
    try {
      final favs = await ApiService().getFavorites(ApiService.loggedInUserId!);
      setState(() {
        _favorites = favs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Favoriler yüklenirken hata oluştu: $e")),
        );
      }
    }
  }

  Future<void> _removeFromFavorites(int productId) async {
    try {
      final success = await ApiService().removeFromFavorites(productId);
      if (success) {
        loadFavorites();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Ürün favorilerden çıkarıldı.")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Hata: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ApiService.loggedInUserId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Favorilerim")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.favorite_border, size: 80, color: Colors.grey),
              const SizedBox(height: 20),
              const Text("Favorilerinizi görmek için giriş yapın.", style: TextStyle(fontSize: 16)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  ).then((_) => loadFavorites());
                },
                child: const Text("Giriş Yap"),
              )
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorilerim"),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: loadFavorites),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                      SizedBox(height: 20),
                      Text("Henüz favori ürününüz yok.", style: TextStyle(fontSize: 16)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: _favorites.length,
                  itemBuilder: (context, index) {
                    final fav = _favorites[index];
                    // Hem küçük harf hem büyük harf kontrolü
                    final productJson = fav['product'] ?? fav['Product'];
                    
                    if (productJson == null) {
                      print("Product data missing for favorite: $fav");
                      return const SizedBox.shrink();
                    }

                    final product = ProductModel.fromJson(productJson);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        leading: SizedBox(
                          width: 60,
                          height: 60,
                          child: product.imageUrl.isNotEmpty && product.imageUrl != "string"
                              ? Image.network(product.imageUrl, fit: BoxFit.cover,
                                  errorBuilder: (c, e, s) => const Icon(Icons.broken_image))
                              : const Icon(Icons.image),
                        ),
                        title: Text(product.productName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("₺${product.price.toStringAsFixed(2)}", style: const TextStyle(color: Color(0xFFD19C97))),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeFromFavorites(product.productId),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailScreen(product: product),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
