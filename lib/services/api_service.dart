import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

class ApiService {
  // ASP.NET Core API bağlantı adresi (HTTP profilindeki port kullanıldı: 5239)
  static String get baseUrl {
    if (kIsWeb) {
      return "http://localhost:5239/api";
    } else {
      return "http://10.0.2.2:5239/api"; // Default for Android Emulator
    }
  }

  static String? loggedInUserName;
  static String? loggedInUserId;
  static int? activeCartId;
  static final ValueNotifier<int> favoritesCountNotifier = ValueNotifier<int>(0);

  Future<void> updateFavoritesCount() async {
    if (loggedInUserId == null) return;
    try {
      final favs = await getFavorites(loggedInUserId!);
      favoritesCountNotifier.value = favs.length;
    } catch (e) {}
  }

  // Misafir sepeti için geçici liste
  static List<dynamic> _guestCartItems = []; // Cache the current cart ID


  Future<List<ProductModel>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Product'));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => ProductModel.fromJson(json)).toList();
      } else {
        throw Exception('Ürünler yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  Future<List<dynamic>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Categories'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Kategoriler yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  Future<List<ProductModel>> getProductsByCategory(int categoryId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Product/getbycategory/$categoryId'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => ProductModel.fromJson(json)).toList();
      } else {
        throw Exception('Ürünler yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  Future<List<ProductModel>> getProductsByPrice(double minPrice, double maxPrice) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Product/getbyprice?minprice=$minPrice&maxprice=$maxPrice'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => ProductModel.fromJson(json)).toList();
      } else {
        throw Exception('Ürünler yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Account/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'Email': email, 'Password': password}),
      );
      if (response.body.isEmpty) {
         return {'success': false, 'message': 'Sunucudan boş yanıt geldi (Kod: ${response.statusCode})'};
      }
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Bağlantı hatası: $e'};
    }
  }

  Future<Map<String, dynamic>> register(String name, String surname, String email, String phone, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Account/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'Name': name,
          'Surname': surname, 
          'Email': email,
          'PhoneNumber': phone,
          'Password': password,
          'RePassword': password
        }),
      );
      if (response.body.isEmpty) {
         return {'success': false, 'message': 'Sunucudan boş yanıt geldi (Kod: ${response.statusCode})'};
      }
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Bağlantı hatası: $e'};
    }
  }

  Future<Map<String, dynamic>> getCart() async {
    try {
      print("Fetching cart... UserID=$loggedInUserId");
      
      // MİSAFİR KULLANICI MI?
      if (loggedInUserId == null) {
        double total = _guestCartItems.fold(0, (sum, item) => sum + (item['totalPrice'] ?? 0));
        return {
          'cartId': 0, // Misafir sepeti ID'si 0
          'totalAmount': total,
          'cartItems': _guestCartItems
        };
      }

      final response = await http.get(Uri.parse('$baseUrl/Carts/getbyuserid/$loggedInUserId'));
      print("GetCart Response (${response.statusCode}): ${response.body}");
      
      if (response.statusCode == 200) {
         if (response.body.isEmpty || response.body == "null") {
            print("Cart is null or empty in DB");
            return {};
         }
         final cart = json.decode(response.body);
         activeCartId = cart['cartId'] ?? cart['CartId'];
         print("ActiveCartId set to: $activeCartId");
         return cart;
      }
      return {}; 
    } catch (e) {
      print("GetCart Exception: $e");
      return {};
    }
  }

  Future<bool> deleteCartItem(int cartItemId) async {
    try {
      if (loggedInUserId == null) {
        _guestCartItems.removeWhere((item) => item['cartItemId'] == cartItemId);
        return true;
      }
      final response = await http.delete(Uri.parse('$baseUrl/CartItem?id=$cartItemId'));
      return response.statusCode == 200;
    } catch (e) {
      print("Delete Cart Item Error: $e");
      return false;
    }
  }

  Future<bool> updateCartItemQuantity(int cartItemId, int newQuantity) async {
    try {
      if (loggedInUserId == null) {
        int index = _guestCartItems.indexWhere((item) => item['cartItemId'] == cartItemId);
        if (index != -1) {
          _guestCartItems[index]['quantity'] = newQuantity;
          // Refresh total price
          double price = _guestCartItems[index]['product']['price'];
          _guestCartItems[index]['totalPrice'] = newQuantity * price;
          return true;
        }
        return false;
      }
      final response = await http.put(
        Uri.parse('$baseUrl/CartItem/updatequantity?cartItemId=$cartItemId&newQuantity=$newQuantity'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Update Quantity Error: $e");
      return false;
    }
  }

  Future<List<dynamic>> fetchCities() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Locations/cities'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print("Fetch Cities Error: $e");
      return [];
    }
  }

  Future<List<dynamic>> fetchTowns(int cityId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Locations/towns/$cityId'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print("Fetch Towns Error: $e");
      return [];
    }
  }

  Future<bool> createOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Order'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(orderData),
      );
      final success = response.statusCode == 200;
      if (success && loggedInUserId == null) {
        _guestCartItems.clear();
      }
      return success;
    } catch (e) {
      print("Create Order Error: $e");
      return false;
    }
  }

  Future<bool> addToCart(int productId, double price, int quantity, {String? productName, String? imageUrl}) async {
    try {
      // MİSAFİR KULLANICI MI?
      if (loggedInUserId == null) {
        // Eğer ürün zaten varsa miktar artır
        int index = _guestCartItems.indexWhere((item) => item['productId'] == productId);
        if (index != -1) {
          _guestCartItems[index]['quantity'] += quantity;
          _guestCartItems[index]['totalPrice'] = _guestCartItems[index]['quantity'] * price;
        } else {
          // Yeni ürün ekle
          _guestCartItems.add({
            'cartItemId': DateTime.now().millisecondsSinceEpoch, // Geçici ID
            'productId': productId,
            'quantity': quantity,
            'totalPrice': price * quantity,
            'product': {
              'productId': productId,
              'productName': productName ?? 'Ürün #$productId',
              'price': price,
              'imageUrl': imageUrl ?? 'https://via.placeholder.com/150'
            }
          });
        }
        return true;
      }

      await getCart();
      if (activeCartId == null || activeCartId == 0) {
        final createCartResponse = await http.post(
          Uri.parse('$baseUrl/Carts'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'userId': loggedInUserId, 
            'createdDate': DateTime.now().toIso8601String(),
            'cartItems': []
          }),
        );
        
        if (createCartResponse.statusCode == 200 || createCartResponse.statusCode == 201) {
           activeCartId = int.tryParse(createCartResponse.body);
        } else {
           throw Exception("Sepet oluşturulamadı: ${createCartResponse.body}");
        }
      }

      if (activeCartId == null || activeCartId == 0) {
        await getCart();
      }

      if (activeCartId == null || activeCartId == 0) {
        throw Exception("Geçerli bir sepet ID alınamadı (FK Hatası Önlemi). Lütfen tekrar deneyin.");
      }

      final response = await http.post(
        Uri.parse('$baseUrl/CartItem'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'cartId': activeCartId,
          'productId': productId,
          'quantity': quantity,
          'totalPrice': (price * quantity).toInt()
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) return true;
      throw Exception("Ürün eklenemedi: ${response.body}");
    } catch (e) {
      print("Add to Cart Error: $e");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCustomerDetails(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Customer/getbyuserid/$userId'));
      if (response.statusCode == 200 && response.body.isNotEmpty && response.body != 'null') {
         return json.decode(response.body);
      }
      // If not found, return a basic map with what we have
      return {
        'firstName': loggedInUserName?.split(' ')[0] ?? '',
        'lastName': '',
        'email': '',
        'phoneNumber': ''
      };
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
    }
  }

  Future<bool> updateCustomerDetails(Map<String, dynamic> customerData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/Customer'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(customerData),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateCustomerName(String userId, String name, String surname) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/Customer/updatenameandsurname?userId=$userId&name=$name&surname=$surname'),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<dynamic>> getOrders(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Order/getbyuserid/$userId'));
      if (response.statusCode == 200) return json.decode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> changePassword(String currentPassword, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Account/changepassword'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'UserId': loggedInUserId,
          'Password': currentPassword,
          'NewPassword': newPassword,
          'ConfirmNewPassword': newPassword
        }),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Hata: $e'};
    }
  }

  // --- Arama ve Favoriler ---

  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Product/search?query=$query'));
      if (response.statusCode == 200) {
        List<dynamic> body = json.decode(response.body);
        return body.map((item) => ProductModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<dynamic>> getFavorites(String userId) async {
    try {
      final userIdEnc = Uri.encodeComponent(userId);
      final url = Uri.parse('$baseUrl/Favorites/getbyuserid/$userIdEnc');
      print("DEBUG: Fetching Favorites - URL: $url");
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print("DEBUG: Fetching Favorites Success: ${data.length} items found.");
        return data;
      }
      print("DEBUG: Fetching Favorites Failed: ${response.statusCode} - ${response.body}");
      return [];
    } catch (e) {
      print("DEBUG: Fetching Favorites Error: $e");
      return [];
    }
  }

  Future<http.Response> postWithResponse(String endpoint, Map<String, dynamic> body) async {
    return await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(body),
    );
  }

  Future<bool> addToFavorites(int productId) async {
    if (loggedInUserId == null) {
      print("AddToFavorites: loggedInUserId is NULL");
      return false;
    }

    try {
      final body = {
        'UserId': loggedInUserId, 
        'ProductId': productId,
        'CreatedDate': DateTime.now().toUtc().toIso8601String().split('.')[0]
      };
      
      print("DEBUG: Adding to Favorites - Body: $body");
      
      final response = await http.post(
        Uri.parse('$baseUrl/Favorites'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        print("DEBUG: AddToFavorites Success: ${response.body}");
        return true;
      }
      print("DEBUG: AddToFavorites Failed: ${response.statusCode} - ${response.body}");
      return false;
    } catch (e) {
      print("DEBUG: AddToFavorites Exception: $e");
      return false;
    }
  }

  Future<bool> removeFromFavorites(int productId) async {
    if (loggedInUserId == null) return false;
    try {
      final userIdEnc = Uri.encodeComponent(loggedInUserId!);
      final url = Uri.parse('$baseUrl/Favorites/RemoveFavorite?userId=$userIdEnc&productId=$productId');
      print("DEBUG: Removing Favorite - URL: $url");
      final response = await http.delete(url);
      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      }
      print("DEBUG: RemoveFavorite Failed: ${response.statusCode} - ${response.body}");
      return false;
    } catch (e) {
      print("DEBUG: RemoveFavorite Error: $e");
      return false;
    }
  }

  Future<bool> checkFavorite(int productId) async {
    if (loggedInUserId == null) return false;
    try {
      final response = await http.get(Uri.parse('$baseUrl/Favorites/check?userId=$loggedInUserId&productId=$productId'));
      if (response.statusCode == 200) {
          return json.decode(response.body) == true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> createSupportRequest(String name, String email, String subject, String message) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Help'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'Name': name,
          'Email': email,
          'Subject': subject,
          'Message': message,
          'CreatedDate': DateTime.now().toIso8601String(),
          'Status': 1,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> createContactRequest(String name, String email, String message) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Contact'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'Name': name,
          'Email': email,
          'Message': message,
          'CreatedDate': DateTime.now().toIso8601String(),
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
