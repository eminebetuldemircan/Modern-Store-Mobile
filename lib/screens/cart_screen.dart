import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Map<String, dynamic>? _cart;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final cartData = await ApiService().getCart();
      setState(() {
        _cart = cartData;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateQuantity(int cartItemId, int currentQty, bool increment) async {
    int newQty = increment ? currentQty + 1 : currentQty - 1;
    
    if (newQty < 1) {
      // Prompt user or just delete. User asked for it to be deleted like close button.
      setState(() => _isLoading = true);
      final success = await ApiService().deleteCartItem(cartItemId);
      if (success) {
        loadCart();
      } else {
        setState(() => _isLoading = false);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürün silinemedi.')));
      }
      return;
    }

    setState(() => _isLoading = true);
    final success = await ApiService().updateCartItemQuantity(cartItemId, newQty);
    if (success) {
      loadCart();
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Miktar güncellenemedi.')));
      }
    }
  }

  Widget _buildCartContent() {
    List<dynamic> items = _cart != null && _cart?['cartItems'] != null ? _cart!['cartItems'] : [];
    double totalAmount = _cart != null && _cart?['totalAmount'] != null ? (_cart!['totalAmount'] as num).toDouble() : 0.0;

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: loadCart,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.7,
            alignment: Alignment.center,
            child: const Text("Sepetiniz boş.", style: TextStyle(fontSize: 18, color: Colors.grey)),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadCart,
      color: const Color(0xFFD19C97),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  return _buildCartItem(context, items[index]);
                },
              ),
              const SizedBox(height: 30),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      color: Colors.grey[100],
                      padding: const EdgeInsets.all(15),
                      child: const Text("Sepet Toplam", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("AraToplam", style: TextStyle(fontSize: 16)),
                              Text("\$${totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 16)),
                            ],
                          ),
                          const Divider(height: 30, thickness: 1),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Toplam", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              Text("\$${totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD19C97),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                              ),
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => const CheckoutScreen())).then((_) => loadCart());
                              },
                              child: const Text("Sipariş Ver", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          )
                        ],
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Sepetim'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
      ),
      body: _isLoading 
         ? const Center(child: CircularProgressIndicator(color: Color(0xFFD19C97)))
         : _errorMessage.isNotEmpty
           ? Center(child: Text(_errorMessage))
           : _buildCartContent(),
    );
  }

  Widget _buildCartItem(BuildContext context, dynamic item) {
    final product = item['product'] ?? {};
    int quantity = item['quantity'] ?? 1;
    int cartItemId = item['cartItemId'] ?? item['CartItemId'];

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
             width: 80,
             height: 80,
             color: Colors.grey[200],
             child: product['imageUrl'] != null && product['imageUrl'] != "string"
                 ? Image.network(product['imageUrl'], fit: BoxFit.cover)
                 : const Center(child: Icon(Icons.image, color: Colors.grey)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product['productName'] ?? product['ProductName'] ?? 'Bilinmeyen Ürün', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 5),
                Text("\$${product['price'] ?? product['Price'] ?? 0}", style: const TextStyle(color: Colors.black87)),
                const SizedBox(height: 10),
                
                // +- Miktar Secici
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.remove, size: 18),
                        onPressed: () => _updateQuantity(cartItemId, quantity, false),
                      ),
                      Text("$quantity", style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.add, size: 18),
                        onPressed: () => _updateQuantity(cartItemId, quantity, true),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red, size: 20),
                onPressed: () async {
                   final success = await ApiService().deleteCartItem(cartItemId);
                   if (success) {
                     loadCart();
                   } else {
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürün silinemedi.')));
                   }
                },
              ),
              const SizedBox(height: 10),
              Text("\$${item['totalPrice'] ?? item['TotalPrice'] ?? 0}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFD19C97))),
            ],
          )
        ],
      ),
    );
  }
}
