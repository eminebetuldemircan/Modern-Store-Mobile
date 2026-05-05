class ProductDataService {
  static String getDescription(String productName, String originalDescription) {
    if (originalDescription.length > 20) return originalDescription;

    final name = productName.toLowerCase();
    
    if (name.contains('telefon') || name.contains('iphone') || name.contains('samsung')) {
      return "Gelişmiş kamera sistemi ve yüksek performanslı işlemcisiyle yeni nesil teknoloji deneyimi. Canlı renkler sunan ekranı ve uzun pil ömrüyle gün boyu kesintisiz kullanım sağlar. Şık tasarımıyla hem tarzınızı yansıtır hem de en güncel uygulamaları akıcı bir şekilde çalıştırır.";
    }
    
    if (name.contains('laptop') || name.contains('bilgisayar') || name.contains('macbook')) {
      return "Üstün performans ve taşınabilirliği bir araya getiren bu cihaz, en zorlu görevlerin bile üstesinden gelmeniz için tasarlandı. Yüksek çözünürlüklü ekranı, hızlı depolama birimi ve ergonomik klavyesiyle hem üretim hem de eğlence için mükemmel bir yardımcıdır.";
    }

    if (name.contains('ayakkabı') || name.contains('spor') || name.contains('nike')) {
      return "Hafif yapısı ve ergonomik tabanıyla her adımda maksimum konfor sunar. Nefes alabilen dış yüzeyi sayesinde ayaklarınızı gün boyu serin tutar. Hem spor aktiviteleri hem de günlük kullanım için modern ve dayanıklı bir seçim.";
    }

    if (name.contains('saat') || name.contains('watch')) {
      return "Zarafet ve fonksiyonelliğin buluştuğu bu özel tasarım, her anınıza değer katar. Dayanıklı cam yapısı, su geçirmezlik özelliği ve hassas mekanizmasıyla uzun yıllar size eşlik edecek zamansız bir aksesuar.";
    }

    if (name.contains('kulaklık') || name.contains('headset')) {
      return "Kristal netliğinde ses kalitesi ve derin bas deneyimi ile müziğin ritmine kapılın. Aktif gürültü engelleme özelliği sayesinde dış dünyadan kopup kendinizi müziğe veya işinize odaklayabilirsiniz. Uzun süreli kullanımlarda bile konfor sağlayan yumuşak yastık yapısı.";
    }

    return originalDescription.isNotEmpty 
      ? originalDescription 
      : "Bu seçkin ürün, kalite ve estetiği ön planda tutan kullanıcılar için özel olarak tasarlanmıştır. Uzun ömürlü kullanım sunan materyalleri ve kullanıcı dostu özellikleriyle günlük hayatınızı kolaylaştıracak bir deneyim sunar.";
  }

  static List<Map<String, String>> getTechnicalInfo(String productName) {
    final name = productName.toLowerCase();
    
    if (name.contains('telefon') || name.contains('iphone') || name.contains('samsung')) {
      return [
        {'Ekran': '6.1 inç Super Retina XDR OLED'},
        {'İşlemci': 'A15 Bionic / Snapdragon 8 Gen 1'},
        {'Depolama': '128GB / 256GB Seçenekleri'},
        {'Kamera': '12MP + 12MP Çift Kamera Sistemi'},
        {'Batarya': '20 Saat Video Oynatma'},
        {'Dayanıklılık': 'IP68 Suya ve Toza Dayanıklılık'},
      ];
    }

    if (name.contains('laptop') || name.contains('bilgisayar')) {
      return [
        {'İşlemci': 'Intel Core i7 / AMD Ryzen 7'},
        {'RAM': '16GB DDR4 3200MHz'},
        {'Depolama': '512GB NVMe SSD'},
        {'Ekran': '15.6 inç Full HD IPS Panel'},
        {'Grafik': 'NVIDIA RTX 3050 4GB'},
        {'Ağırlık': '1.8 kg Ultra Hafif'},
      ];
    }

    if (name.contains('ayakkabı')) {
      return [
        {'Malzeme': '%100 Orijinal Deri / File Üst Yüzey'},
        {'Taban': 'Hava Kanallı Kauçuk Taban'},
        {'Kullanım': 'Günlük / Koşu / Yürüyüş'},
        {'Özellik': 'Antibakteriyel İç Taban'},
        {'Menşei': 'Türkiye'},
      ];
    }

    return [
      {'Marka': 'Premium Marka'},
      {'Garanti': '2 Yıl Distribütör Garantili'},
      {'Durum': 'Sıfır Ürün / Orijinal Kutu'},
      {'Kargo': 'Aynı Gün Ücretsiz Kargo'},
    ];
  }
}
