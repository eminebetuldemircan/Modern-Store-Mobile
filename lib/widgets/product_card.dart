import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../services/favorites_manager.dart';
import '../screens/product_detail_screen.dart';

class ProductCard extends StatefulWidget {
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isLoadingFav = false;

  @override
  void initState() {
    super.initState();
    FavoritesManager().addListener(_updateState);
  }

  @override
  void dispose() {
    FavoritesManager().removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    if (mounted) setState(() {});
  }

  Future<void> _toggleFavorite() async {
    if (ApiService.loggedInUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Favorilere eklemek için giriş yapın."))
      );
      return;
    }

    if (_isLoadingFav) return;

    setState(() => _isLoadingFav = true);
    try {
      final bool isCurrentlyFav = FavoritesManager().isFavorite(widget.product.productId);
      final String? errorMessage = await FavoritesManager().toggleFavorite(widget.product.productId);
      
      if (mounted) {
        if (errorMessage == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isCurrentlyFav ? "Favorilerden çıkarıldı." : "Favorilere eklendi!"),
              duration: const Duration(seconds: 1),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e")));
    } finally {
      if (mounted) setState(() => _isLoadingFav = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          // Ürün Resmi
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProductDetailScreen(product: widget.product)),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                child: widget.product.imageUrl.isNotEmpty && widget.product.imageUrl != "string"
                    ? Image.network(widget.product.imageUrl, fit: BoxFit.contain, 
                        errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 50, color: Colors.grey))
                    : const Icon(Icons.image, size: 50, color: Colors.grey),
              ),
            ),
          ),
          
          // Ürün Bilgileri
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 5),
            child: Column(
              children: [
                Text(
                  widget.product.productName,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "₺${widget.product.price.toStringAsFixed(2)}",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "₺${widget.product.price.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: Colors.grey, 
                        fontSize: 12, 
                        decoration: TextDecoration.lineThrough
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Alt Butonlar
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey[100]!)),
            ),
            child: Row(
              children: [
                _buildActionButton(
                  icon: Icons.visibility_outlined,
                  label: "Detay",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProductDetailScreen(product: widget.product)),
                    );
                  },
                ),
                _buildActionButton(
                  icon: FavoritesManager().isFavorite(widget.product.productId) ? Icons.favorite : Icons.favorite_border,
                  iconColor: FavoritesManager().isFavorite(widget.product.productId) ? Colors.red : null,
                  label: "Favori",
                  onTap: _toggleFavorite,
                  isLoading: _isLoadingFav,
                ),
                _buildActionButton(
                  icon: Icons.shopping_cart_outlined,
                  label: "Sepete Ekle",
                  onTap: () async {
                    try {
                      final success = await ApiService().addToCart(
                        widget.product.productId, 
                        widget.product.price, 
                        1,
                        productName: widget.product.productName,
                        imageUrl: widget.product.imageUrl
                      );
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Sepete eklendi!"))
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll("Exception: ", "")))
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? iconColor,
    bool isLoading = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(right: BorderSide(color: Colors.grey[100]!)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              else
                Icon(icon, size: 16, color: iconColor ?? const Color(0xFFD19C97)),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
