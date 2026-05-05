import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'login_screen.dart';
import '../widgets/product_card.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService _apiService = ApiService();
  
  List<dynamic> _categories = [];
  List<ProductModel> _products = [];
  bool _isLoading = true;
  
  int? _selectedCategoryId;
  String _selectedPriceRange = "All Price";

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final categories = await _apiService.getCategories();
      final products = await _apiService.fetchProducts();
      
      setState(() {
        _categories = categories;
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _filterByCategory(int categoryId) async {
    setState(() => _isLoading = true);
    try {
      final products = await _apiService.getProductsByCategory(categoryId);
      setState(() {
        _selectedCategoryId = categoryId;
        _selectedPriceRange = "All Price"; // Reset price filter when category changes
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _filterByPrice(double min, double max, String label) async {
    setState(() => _isLoading = true);
    try {
      final products = await _apiService.getProductsByPrice(min, max);
      setState(() {
        _selectedPriceRange = label;
        _selectedCategoryId = null; // Reset category filter when price changes
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _clearFilters() async {
    setState(() => _isLoading = true);
    try {
      final products = await _apiService.fetchProducts();
      setState(() {
        _selectedCategoryId = null;
        _selectedPriceRange = "All Price";
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
       setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Ürünler ve Kategoriler'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
      ),
      body: Column(
        children: [
          // Kategoriler Yatay Liste
          if (_categories.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: _categories.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final isSelected = _selectedCategoryId == null && _selectedPriceRange == "All Price";
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: const Text("Tümü"),
                        selected: isSelected,
                        onSelected: (_) => _clearFilters(),
                        selectedColor: Theme.of(context).primaryColor,
                      ),
                    );
                  }
                  
                  final category = _categories[index - 1];
                  final isSelected = _selectedCategoryId == category['categoryId'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(category['categoryName'] ?? 'Kategori'),
                      selected: isSelected,
                      onSelected: (_) => _filterByCategory(category['categoryId']),
                      selectedColor: Theme.of(context).primaryColor,
                    ),
                  );
                },
              ),
            ),
            
          const Divider(),
          
          // Fiyat Filtresi
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 5.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Fiyata Göre Filtrele:", style: TextStyle(fontWeight: FontWeight.bold)),
                DropdownButton<String>(
                  value: _selectedPriceRange,
                  items: [
                    const DropdownMenuItem(value: "All Price", child: Text("Tümü")),
                    const DropdownMenuItem(value: "\$0 - \$10", child: Text("\$0 - \$10")),
                    const DropdownMenuItem(value: "\$10 - \$100", child: Text("\$10 - \$100")),
                    const DropdownMenuItem(value: "\$100 - \$200", child: Text("\$100 - \$200")),
                    const DropdownMenuItem(value: "\$200 - \$300", child: Text("\$200 - \$300")),
                    const DropdownMenuItem(value: "\$300 - \$1000", child: Text("\$300 - \$1000")),
                  ],
                  onChanged: (val) {
                    if (val == "All Price") _clearFilters();
                    else if (val == "\$0 - \$10") _filterByPrice(0, 10, val!);
                    else if (val == "\$10 - \$100") _filterByPrice(10, 100, val!);
                    else if (val == "\$100 - \$200") _filterByPrice(100, 200, val!);
                    else if (val == "\$200 - \$300") _filterByPrice(200, 300, val!);
                    else if (val == "\$300 - \$1000") _filterByPrice(300, 1000, val!);
                  },
                ),
              ],
            ),
          ),
          
          const Divider(),
          
          // Ürünler Grid
          Expanded(
            child: _isLoading 
              ? Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor))
              : _products.isEmpty
                ? const Center(child: Text("Bu filtreye uygun ürün bulunamadı."))
                : GridView.builder(
                    padding: const EdgeInsets.all(15),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                    ),
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final product = _products[index];
                      return ProductCard(product: product);
                    },
                  ),
          )
        ],
      ),
    );
  }
}
