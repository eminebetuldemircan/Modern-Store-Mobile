import 'package:flutter/material.dart';
import 'api_service.dart';

class FavoritesManager extends ChangeNotifier {
  static final FavoritesManager _instance = FavoritesManager._internal();
  factory FavoritesManager() => _instance;
  FavoritesManager._internal();

  final Set<int> _favoritedIds = {};
  bool _isSyncing = false;

  Set<int> get favoritedIds => _favoritedIds;
  bool get isSyncing => _isSyncing;

  bool isFavorite(int productId) => _favoritedIds.contains(productId);

  Future<void> sync() async {
    if (ApiService.loggedInUserId == null) return;
    _isSyncing = true;
    notifyListeners();
    try {
      final favs = await ApiService().getFavorites(ApiService.loggedInUserId!);
      _favoritedIds.clear();
      for (var f in favs) {
        // Çok katmanlı kontrol: favorites objesinde veya içindeki product objesinde ID ara
        final pid = f['productId'] ?? f['ProductId'] ?? 
                    f['product']?['productId'] ?? f['product']?['ProductId'] ??
                    f['Product']?['productId'] ?? f['Product']?['ProductId'];
                    
        if (pid != null) {
          _favoritedIds.add(int.parse(pid.toString()));
        }
      }
      print("Favorites Synced: ${_favoritedIds.length} items.");
    } catch (e) {
      print("Sync Favorites Error: $e");
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<String?> toggleFavorite(int productId) async {
    if (ApiService.loggedInUserId == null) return "Giriş yapmanız gerekiyor.";

    if (isFavorite(productId)) {
      final success = await ApiService().removeFromFavorites(productId);
      if (success) {
        _favoritedIds.remove(productId);
        notifyListeners();
        return null;
      } else {
        return "Ürün favorilerden çıkarılamadı.";
      }
    } else {
      // Önce API'ye eklemeyi dene
      try {
        final body = {
          'UserId': ApiService.loggedInUserId,
          'ProductId': productId,
          'CreatedDate': DateTime.now().toUtc().toIso8601String().split('.')[0]
        };
        
        final response = await ApiService().postWithResponse('/Favorites', body);
        
        if (response.statusCode == 200 || response.statusCode == 201) {
          _favoritedIds.add(productId);
          notifyListeners();
          return null;
        } else if (response.statusCode == 400 && response.body.contains("zaten favorilerinizde")) {
          // Eğer zaten varsa, yerel listeye ekle ve başarılı say
          _favoritedIds.add(productId);
          notifyListeners();
          return null;
        } else {
          return "Ürün favorilere eklenemedi: ${response.body}";
        }
      } catch (e) {
        return "Bağlantı hatası: $e";
      }
    }
  }
}
