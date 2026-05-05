import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';
import 'main_screen.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFeaturesSection(),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 25.0),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: 40, child: Divider(thickness: 2)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        "Popüler Ürünler",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 40, child: Divider(thickness: 2)),
                  ],
                ),
              ),
            ),
            _buildProductsGrid(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Row(
        children: [
          Text("Modern Mağaza", style: TextStyle(fontSize: 18)),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search), 
          onPressed: () {
            showSearch(
              context: context,
              delegate: ProductSearchDelegate(),
            );
          }
        ),
        IconButton(
          icon: const Icon(Icons.favorite_border), 
          onPressed: () {
             final state = context.findAncestorStateOfType<MainScreenState>();
             if (state != null) {
               state.changeTab(2);
             } else {
               // Fallback if MainScreenState is not found
               ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(content: Text("Favoriler sayfasına gidilemedi."))
               );
             }
          }
        ),
      ],
    );
  }

  Widget _buildFeaturesSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FeatureItem(icon: Icons.check, title: "Kaliteli Ürün"),
            _FeatureItem(icon: Icons.local_shipping, title: "Ücretsiz Kargo"),
            _FeatureItem(icon: Icons.sync, title: "14 Gün İade"),
            _FeatureItem(icon: Icons.support_agent, title: "7/24 Destek"),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: FutureBuilder<List<ProductModel>>(
        future: ApiService().fetchProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Hata: ${snapshot.error}", style: const TextStyle(color: Colors.red)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Ürün bulunamadı."));
          }

          final products = snapshot.data!;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7, 
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
            ),
            itemBuilder: (context, index) {
              return ProductCard(product: products[index]);
            },
          );
        },
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const _FeatureItem({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 15),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      width: 250, 
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFD19C97), size: 30),
          const SizedBox(width: 15),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.black87)),
        ],
      ),
    );
  }
}

class _ProductCard extends StatefulWidget {
  final ProductModel product;

  const _ProductCard({required this.product});

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  color: Colors.grey[100],
                  child: widget.product.imageUrl.isNotEmpty && widget.product.imageUrl != "string"
                    ? Image.network(widget.product.imageUrl, fit: BoxFit.cover, 
                      errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)))
                    : const Center(child: Icon(Icons.image, size: 50, color: Colors.grey)), 
                ),
                Positioned(
                  top: 5,
                  right: 5,
                  child: IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? Colors.red : Colors.grey,
                    ),
                    onPressed: _toggleFavorite,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                Text(widget.product.productName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 5),
                Text("₺${widget.product.price.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[300]!)), 
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
               Expanded(
                  child: TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductDetailScreen(product: widget.product),
                        ),
                      );
                    },
                    icon: const Icon(Icons.visibility, size: 16, color: Color(0xFFD19C97)),
                    label: const Text("Detay", style: TextStyle(color: Colors.black87, fontSize: 12)),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
                    onPressed: () async {
                       try {
                         final success = await ApiService().addToCart(
                           widget.product.productId, 
                           widget.product.price, 
                           1,
                           productName: widget.product.productName,
                           imageUrl: widget.product.imageUrl
                         );
                         if (success) {
                           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sepete eklendi!")));
                         }
                       } catch (e) {
                         ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(content: Text(e.toString().replaceAll("Exception: ", "")))
                         );
                       }
                    },
                    icon: const Icon(Icons.shopping_cart, size: 16, color: Color(0xFFD19C97)),
                    label: const Text("Ekle", style: TextStyle(color: Colors.black87, fontSize: 12)),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class ProductSearchDelegate extends SearchDelegate {
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(child: Text("Ürün ismini yazmaya başlayın..."));
    }
    // Kelime ve harf içeren ürünleri getirmek için yerel filtreleme de ekliyoruz
    return FutureBuilder<List<ProductModel>>(
      future: ApiService().fetchProducts(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        
        final suggestions = snapshot.data!.where((p) {
          final name = p.productName.toLowerCase();
          final q = query.toLowerCase();
          return name.contains(q);
        }).toList();

        if (suggestions.isEmpty) {
          return const Center(child: Text("Eşleşen ürün bulunamadı."));
        }

        return ListView.builder(
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final p = suggestions[index];
            return ListTile(
              leading: p.imageUrl.isNotEmpty ? Image.network(p.imageUrl, width: 50, errorBuilder: (c,e,s) => const Icon(Icons.image)) : const Icon(Icons.image),
              title: Text(p.productName),
              subtitle: Text("₺${p.price}"),
              onTap: () {
                query = p.productName;
                showResults(context);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildSearchResults() {
    if (query.isEmpty) {
      return const Center(child: Text("Ürün arayın..."));
    }

    return FutureBuilder<List<ProductModel>>(
      future: ApiService().searchProducts(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text("Hata: ${snapshot.error}"));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Ürün bulunamadı."));
        }

        final products = snapshot.data!;
        return GridView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.7,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemBuilder: (context, index) {
            return ProductCard(product: products[index]);
          },
        );
      },
    );
  }
}

// _ProductCard class removed as it is now a separate widget in ../widgets/product_card.dart
