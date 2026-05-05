import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Map<String, dynamic>? _cart;
  List<dynamic> _cities = [];
  List<dynamic> _towns = [];
  
  String? _selectedCityId;
  String? _selectedTownId;
  bool _isLoading = true;
  bool _isSubmitting = false;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final cartData = await ApiService().getCart();
      final citiesData = await ApiService().fetchCities();
      
      setState(() {
        _cart = cartData;
        _cities = citiesData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _onCityChanged(String? cityId) async {
    if (cityId == null) return;
    setState(() {
      _selectedCityId = cityId;
      _selectedTownId = null;
      _towns = [];
    });
    
    final townsData = await ApiService().fetchTowns(int.parse(cityId));
    setState(() {
      _towns = townsData;
    });
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCityId == null || _selectedTownId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen şehir ve ilçe seçiniz.')));
      return;
    }

    setState(() => _isSubmitting = true);

    List<dynamic> cartItems = _cart != null && _cart?['cartItems'] != null ? _cart!['cartItems'] : [];
    double totalAmount = _cart != null && _cart?['totalAmount'] != null ? (_cart!['totalAmount'] as num).toDouble() : 0.0;

    final orderData = {
      "orderDate": DateTime.now().toIso8601String(),
      "totalAmount": totalAmount,
      "orderStatus": "Hazırlanıyor",
      "shippingAdress": _addressController.text,
      "shippingCityId": int.parse(_selectedCityId!),
      "shippingTownId": int.parse(_selectedTownId!),
      "customerId": _cart?['customerId'] ?? 0,
      "customerName": _nameController.text,
      "customerSurname": _surnameController.text,
      "customerEmail": _emailController.text,
      "customerPhone": _phoneController.text,
      "userId": ApiService.loggedInUserId,
      "cartId": _cart?['cartId'] ?? 0,
      "orderItems": cartItems.map((item) => {
        "productId": item['productId'],
        "quantity": item['quantity'],
        "totalPrice": item['totalPrice']
      }).toList(),
    };

    final success = await ApiService().createOrder(orderData);

    setState(() => _isSubmitting = false);

    if (success) {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
            content: const Text("Siparişiniz başarıyla alındı! Teşekkür ederiz.", textAlign: TextAlign.center),
            actions: [
              TextButton(
                onPressed: () {
                   // Refresh active cart cache if needed
                   ApiService.activeCartId = null;
                   Navigator.of(context).pop(); // Close dialog
                   Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text("Ana Sayfaya Dön"),
              )
            ],
          )
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sipariş oluşturulurken bir hata oluştu.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> items = _cart != null && _cart?['cartItems'] != null ? _cart!['cartItems'] : [];
    double totalAmount = _cart != null && _cart?['totalAmount'] != null ? (_cart!['totalAmount'] as num).toDouble() : 0.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Ödeme / Sipariş Verme'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFD19C97)))
        : SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Sipariş Bilgileri", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    
                    Row(
                      children: [
                         Expanded(child: _buildTextField("Ad", _nameController)),
                         const SizedBox(width: 15),
                         Expanded(child: _buildTextField("Soyad", _surnameController)),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                         Expanded(child: _buildTextField("E-mail", _emailController, isEmail: true)),
                         const SizedBox(width: 15),
                         Expanded(child: _buildTextField("Telefon", _phoneController, isPhone: true)),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                         Expanded(child: _buildLocationDropdown("Şehir", _cities, _selectedCityId, _onCityChanged, "cityId", "cityname")),
                         const SizedBox(width: 15),
                         Expanded(child: _buildLocationDropdown("İlçe", _towns, _selectedTownId, (val) => setState(() => _selectedTownId = val), "townId", "townname")),
                      ],
                    ),
                    const SizedBox(height: 15),
                    _buildTextField("Adres Detay (Mahalle, Sokak, No)", _addressController),
                    
                    const SizedBox(height: 40),
                    
                    // Sipariş Toplam Kartı
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            color: Colors.grey[100],
                            padding: const EdgeInsets.all(15),
                            child: const Text("Sipariş Toplam", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Ürünler", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 10),
                                ...items.map((item) {
                                  final product = item['product'] ?? {};
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 5.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(child: Text("${product['productName'] ?? 'Ürün'} x ${item['quantity']}", style: const TextStyle(color: Colors.black87), overflow: TextOverflow.ellipsis)),
                                        Text("\$${item['totalPrice'] ?? 0.0}", style: const TextStyle(color: Colors.black87)),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                const Divider(height: 30),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text("AraToplam", style: TextStyle(fontSize: 16)),
                                    Text("\$${totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 16)),
                                  ],
                                ),
                                const Divider(height: 30),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text("Toplam", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    Text("\$${totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                                  ],
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD19C97),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                          elevation: 0,
                        ),
                        onPressed: _isSubmitting ? null : _submitOrder,
                        child: _isSubmitting 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Siparişi Tamamla", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller, {bool isEmail = false, bool isPhone = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isEmail ? TextInputType.emailAddress : (isPhone ? TextInputType.phone : TextInputType.text),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "$hint giriniz";
        }
        if (isEmail && !value.contains("@")) {
          return "Geçersiz e-mail";
        }
        return null;
      },
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        errorStyle: const TextStyle(height: 0.8),
      ),
    );
  }

  Widget _buildLocationDropdown(String hint, List<dynamic> data, String? selectedId, Function(String?) onChanged, String idKey, String nameKey) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      height: 55,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          hint: Text(hint),
          value: selectedId,
          items: data.map((item) {
            return DropdownMenuItem<String>(
              value: item[idKey].toString(),
              child: Text(item[nameKey].toString()),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
