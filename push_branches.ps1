Set-Location -Path "c:\Users\DEMIRCAN\Desktop\E-CommerceProject - Copy\ecommerce_mobile_app"

# Initialize Git
git init
git remote add origin https://github.com/eminebetuldemircan/Modern-Store-Mobile.git
git checkout -b main

# 1. Branch: main
git add pubspec.yaml pubspec.lock .gitignore android ios web windows linux macos test README.md
git add lib/main.dart
git commit -m "Flutter altyapisini kurdum ve projenin temel klasor mimarisini olusturdum."
git push -u origin main

# 2. Branch: feature/ui-screens
git checkout -b feature/ui-screens
git add lib/screens/home_screen.dart lib/screens/categories_screen.dart lib/screens/product_detail_screen.dart lib/screens/favorites_screen.dart lib/screens/main_screen.dart lib/widgets lib/theme
git commit -m "Ana sayfa, kategoriler ve urun detaylari gibi temel ekranlarin kullanici arayuzu (UI) tasarimlarini modern bir yaklasimla kodladim."
git push -u origin feature/ui-screens

# 3. Branch: feature/api-integration
git checkout -b feature/api-integration
git add lib/services lib/core lib/models
git commit -m "Mobil uygulamanin backend (API) ile konusabilmesi icin servis katmanini yazdim ve veri cekme islemlerini bagladim."
git push -u origin feature/api-integration

# 4. Branch: feature/auth-and-profile
git checkout -b feature/auth-and-profile
git add lib/screens/login_screen.dart lib/screens/register_screen.dart lib/screens/profile_screen.dart lib/screens/support_screen.dart
git commit -m "Kullanici giris/cikis islemlerini (Token bazli), adres yonetimini, magaza konumu haritasini ve profil sayfasindaki degerlendirme ozelliklerini sisteme entegre ettim."
git push -u origin feature/auth-and-profile

# 5. Branch: feature/cart-and-checkout
git checkout -b feature/cart-and-checkout
git add lib/screens/cart_screen.dart lib/screens/checkout_screen.dart
git commit -m "Hem kayitli kullanicilar hem de uye olmayan (misafir) kullanicilar icin sepet yonetimini ve siparis olusturma (Checkout) senaryolarini sorunsuz hale getirdim."
git push -u origin feature/cart-and-checkout

# 6. Branch: feature/final-polishing
git checkout -b feature/final-polishing
git add .
git commit -m "Uygulmanin kalan tum eksiklerini, baglantilarini ve tasarim iyilestirmelerini tamamladim."
git push -u origin feature/final-polishing

git checkout main
