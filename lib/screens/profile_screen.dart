import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import '../services/auth_manager.dart';
import 'support_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    AuthManager().addListener(_update);
  }

  @override
  void dispose() {
    AuthManager().removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = AuthManager().isLoggedIn;

    if (!isLoggedIn) {
      return _buildLoginRequired();
    }

    const primaryColor = Color(0xFFD19C97);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          children: [
            const Text("Profilim", style: TextStyle(fontSize: 18, color: Colors.black)),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hoşgeldin Bölümü
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: primaryColor.withOpacity(0.1),
                    child: const Icon(Icons.person, color: primaryColor, size: 30),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Merhaba,", style: TextStyle(color: Colors.grey, fontSize: 14)),
                      Text(
                        ApiService.loggedInUserName ?? "", 
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const Divider(height: 1, thickness: 1),

            // Siparişler Seksiyonu
            _buildSectionHeader("Siparişler"),
            _buildListTile(Icons.shopping_bag_outlined, "Siparişlerim", () => _showOrders(context)),
            _buildListTile(Icons.replay, "Tekrar Satın Al", () => _showRepurchase(context)),

            const Divider(height: 20, thickness: 1),

            // Hesabım Seksiyonu
            _buildSectionHeader("Hesabım"),
            _buildListTile(Icons.person_outline, "Kişisel Bilgilerim", () => _showProfileInfo(context)),
            _buildListTile(Icons.location_on_outlined, "Adresler", () => _showAddresses(context)),
            _buildListTile(Icons.support_agent, "Destek", () => _showSupport(context)),
            _buildListTile(Icons.contact_support_outlined, "İletişim", () => _showContact(context)),
            _buildListTile(Icons.storefront_outlined, "Mağazamız", () => _showStoreInfo(context)),

            const Divider(height: 20, thickness: 1),

            // Diğer Seksiyonu
            _buildSectionHeader("Diğer"),
            _buildListTile(Icons.star_border, "Uygulamayı Değerlendir", () => _showAppRatingModal(context)),
            _buildListTile(Icons.help_outline, "Sık Sorulan Sorular (SSS)", () => _showFAQ(context)),
            _buildListTile(Icons.assignment_outlined, "Şartlar ve Koşullar", () => _showTerms(context)),
            _buildListTile(Icons.privacy_tip_outlined, "Yasal ve Gizlilik", () => _showPrivacy(context)),
            _buildListTile(Icons.logout, "Çıkış Yap", () {
               AuthManager().logout();
            }, color: Colors.redAccent),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  void _showSupport(BuildContext context) {
    final nameController = TextEditingController(text: AuthManager().userName ?? "");
    final emailController = TextEditingController();
    final subjectController = TextEditingController();
    final messageController = TextEditingController();
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Destek Talebi", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "DESTEK İÇİN MESAJ GÖNDERİN",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.black54),
                ),
                const SizedBox(height: 20),
                _buildProfileField("Adınız", nameController),
                const SizedBox(height: 15),
                _buildProfileField("Email Adresiniz", emailController, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 15),
                _buildProfileField("Konu", subjectController),
                const SizedBox(height: 15),
                _buildProfileField("Mesajınız", messageController, maxLines: 5),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD19C97),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    ),
                    onPressed: isSubmitting ? null : () async {
                      if (nameController.text.isEmpty || emailController.text.isEmpty || messageController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lütfen tüm alanları doldurun.")));
                        return;
                      }

                      setModalState(() => isSubmitting = true);
                      final success = await ApiService().createSupportRequest(
                        nameController.text,
                        emailController.text,
                        subjectController.text,
                        messageController.text,
                      );
                      setModalState(() => isSubmitting = false);

                      if (success) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Destek talebiniz başarıyla alındı."), backgroundColor: Colors.green),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Talep gönderilemedi. Lütfen sunucunun açık olduğundan emin olun."), backgroundColor: Colors.red),
                        );
                      }
                    },
                    child: isSubmitting 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Destek Talebi Oluştur", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

  // Method to support multi-line text fields in modals
  Widget _buildProfileField(String label, TextEditingController controller, {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black54)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(0), borderSide: BorderSide(color: Colors.grey[300]!)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(0), borderSide: BorderSide(color: Colors.grey[200]!)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(0), borderSide: const BorderSide(color: Color(0xFFD19C97))),
          ),
        ),
      ],
    );
  }
  void _showContact(BuildContext context) {
    final nameController = TextEditingController(text: AuthManager().userName ?? "");
    final emailController = TextEditingController();
    final messageController = TextEditingController();
    bool isSubmitting = false;
    const primaryColor = Color(0xFFD19C97);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("İletişim", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 10),
                const Center(
                  child: Text(
                    "BİZİMLE İLETİŞİME GEÇİN",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 25),
                
                const Text("Sorularınız İçin İletişime Geçin", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 15),
                _buildProfileField("Adınız", nameController),
                const SizedBox(height: 10),
                _buildProfileField("Email Adresiniz", emailController, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 10),
                _buildProfileField("Mesaj", messageController, maxLines: 4),
                
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    ),
                    onPressed: isSubmitting ? null : () async {
                      if (nameController.text.isEmpty || emailController.text.isEmpty || messageController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lütfen tüm alanları doldurun.")));
                        return;
                      }
                      setModalState(() => isSubmitting = true);
                      final success = await ApiService().createContactRequest(nameController.text, emailController.text, messageController.text);
                      setModalState(() => isSubmitting = false);
                      if (success) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mesajınız başarıyla iletildi."), backgroundColor: Colors.green));
                      }
                    },
                    child: isSubmitting ? const CircularProgressIndicator(color: Colors.white) : const Text("Mesaj Gönder", style: TextStyle(color: Colors.white)),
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

  void _showStoreInfo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Mağazamız", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 15),
            
            // Harita Görünümü (Placeholder)
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(15),
                image: const DecorationImage(
                  image: NetworkImage("https://www.google.com/maps/d/thumbnail?mid=1Q0rT2F7z4T72vYcQ5nB_YkXp1eE&hl=tr"),
                  fit: BoxFit.cover,
                ),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                   Container(
                     padding: const EdgeInsets.all(10),
                     decoration: BoxDecoration(
                       color: Colors.white.withOpacity(0.8),
                       shape: BoxShape.circle,
                     ),
                     child: const Icon(Icons.location_on, color: Colors.redAccent, size: 40),
                   ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            
            _buildContactInfoTile(Icons.location_on_outlined, "123 Sokak, İstanbul, Türkiye"),
            _buildContactInfoTile(Icons.email_outlined, "info@modernmagaza.com"),
            _buildContactInfoTile(Icons.phone_outlined, "+90 212 345 6789"),
            
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD19C97),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                   ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text("Harita uygulamasına yönlendiriliyor...")));
                },
                icon: const Icon(Icons.directions, color: Colors.white),
                label: const Text("Yol Tarifi Al", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfoTile(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFFD19C97)),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: Colors.black87))),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 15, bottom: 5),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildListTile(IconData icon, String title, VoidCallback onTap, {Color? color}) {
    const primaryColor = Color(0xFFD19C97);
    return ListTile(
      leading: Icon(icon, color: color ?? primaryColor),
      title: Text(title, style: TextStyle(fontSize: 15, color: color ?? Colors.black87)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
    );
  }

  // --- Modal / Dialog Metotları ---

  void _showProfileInfo(BuildContext context) async {
    showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator()));
    try {
      final details = await ApiService().getCustomerDetails(ApiService.loggedInUserId!);
      Navigator.pop(context);

      if (!mounted) return;

      final nameController = TextEditingController(text: details['firstName'] ?? '');
      final surnameController = TextEditingController(text: details['lastName'] ?? '');
      final emailController = TextEditingController(text: details['email'] ?? '');
      final phoneController = TextEditingController(text: details['phoneNumber'] ?? '');

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
        builder: (context) => StatefulBuilder(
          builder: (ctx, setModalState) => Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Kişisel Bilgilerim", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildProfileField("Ad", nameController),
                  const SizedBox(height: 15),
                  _buildProfileField("Soyad", surnameController),
                  const SizedBox(height: 15),
                  _buildProfileField("E-Posta", emailController, keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 15),
                  _buildProfileField("Telefon", phoneController, keyboardType: TextInputType.phone),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD19C97),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () async {
                        final updateData = {
                          "customerId": details['customerId'],
                          "firstName": nameController.text,
                          "lastName": surnameController.text,
                          "email": emailController.text,
                          "phoneNumber": phoneController.text,
                          "userId": ApiService.loggedInUserId,
                        };

                        showDialog(context: ctx, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator()));
                        final success = await ApiService().updateCustomerDetails(updateData);
                        Navigator.pop(ctx);

                        if (success) {
                          setState(() {
                             ApiService.loggedInUserName = "${nameController.text} ${surnameController.text}";
                          });
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Bilgileriniz başarıyla güncellendi.")));
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Güncelleme sırasında bir hata oluştu.")));
                        }
                      },
                      child: const Text("Bilgileri Güncelle", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
    }
  }



  void _showOrders(BuildContext context) async {
    showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator()));
    try {
      final orders = await _apiService.getOrders(ApiService.loggedInUserId!);
      Navigator.pop(context);
      
      if (!mounted) return;
      
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.only(top: 10),
          height: MediaQuery.of(context).size.height * 0.85,
          child: Column(
            children: [
              Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 15),
              const Text("Siparişlerim", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              const SizedBox(height: 5),
              Text("${orders.length} Sipariş Bulundu", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              const Divider(height: 30),
              Expanded(
                child: orders.isEmpty 
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey[300]),
                          const SizedBox(height: 15),
                          const Text("Henüz bir siparişiniz yok.", style: TextStyle(color: Colors.grey, fontSize: 16)),
                        ],
                       )
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final o = orders[index];
                        final items = o['orderItems'] as List? ?? [];
                        final dateStr = o['orderDate'] != null ? o['orderDate'].toString().split('T')[0] : 'Bilinmiyor';
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.grey[200]!),
                            boxShadow: [BoxShadow(color: Colors.grey[100]!, blurRadius: 10, offset: const Offset(0, 5))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text("Sipariş #${o['orderId']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        const SizedBox(height: 4),
                                        Text(dateStr, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(o['orderStatus']).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        o['orderStatus'] ?? 'Hazırlanıyor',
                                        style: TextStyle(color: _getStatusColor(o['orderStatus']), fontWeight: FontWeight.w600, fontSize: 11),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              const Divider(height: 1),
                              
                              // Ürün Görselleri
                              SizedBox(
                                height: 100,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.all(12),
                                  itemCount: items.length,
                                  itemBuilder: (ctx, idx) {
                                    final p = items[idx]['product'] ?? {};
                                    return Container(
                                      width: 75,
                                      margin: const EdgeInsets.only(right: 12),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: Colors.grey[100]!),
                                        image: DecorationImage(
                                          image: NetworkImage(p['imageUrl'] ?? 'https://via.placeholder.com/150'),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              const Divider(height: 1),
                              Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("${items.length} Ürün", style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w500)),
                                    Text("\$${o['totalAmount']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFFD19C97))),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
        )
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
    }
  }

  void _showRepurchase(BuildContext context) async {
    showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator()));
    try {
      final orders = await _apiService.getOrders(ApiService.loggedInUserId!);
      Navigator.pop(context);

      // Extract unique products from orders
      final Map<int, dynamic> products = {};
      for (var order in orders) {
        final items = order['orderItems'] as List? ?? [];
        for (var item in items) {
          final p = item['product'];
          if (p != null) {
            products[p['productId']] = p;
          }
        }
      }

      final productList = products.values.toList();

      if (!mounted) return;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) => Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Tekrar Satın Al", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              const Text("Daha önce satın aldığınız ürünler", style: TextStyle(color: Colors.grey)),
              const Divider(height: 30),
              Expanded(
                child: productList.isEmpty
                  ? const Center(child: Text("Henüz bir ürün satın almamışsınız."))
                  : ListView.builder(
                      itemCount: productList.length,
                      itemBuilder: (context, index) {
                        final p = productList[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[200]!),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 70, height: 70,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  image: DecorationImage(image: NetworkImage(p['imageUrl'] ?? 'https://via.placeholder.com/150'), fit: BoxFit.cover),
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p['productName'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text("\$${p['price']}", style: const TextStyle(color: Color(0xFFD19C97), fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_shopping_cart, color: Color(0xFFD19C97)),
                                onPressed: () async {
                                  final success = await _apiService.addToCart(p['productId'], (p['price'] as num).toDouble(), 1);
                                  if (success && mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ürün sepete eklendi!")));
                                  }
                                },
                              )
                            ],
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
    }
  }

  static List<Map<String, String>> savedAddresses = [];
  static List<String> deletedOrderAddresses = [];

  void _showAddresses(BuildContext context) async {
    showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator()));
    
    // Geçmiş siparişlerden adresleri getir
    final orders = [];
    try {
      final fetchedOrders = await _apiService.getOrders(ApiService.loggedInUserId!);
      orders.addAll(fetchedOrders);
    } catch (e) {
       // Sipariş yoksa veya hata olursa boş liste
    }
    
    final List<Map<String, String>> orderAddresses = [];
    for (var order in orders) {
      if (order['shippingAdress'] != null && order['shippingAdress'].toString().isNotEmpty) {
        orderAddresses.add({
          'title': 'Geçmiş Sipariş Adresi',
          'address': order['shippingAdress'].toString(),
          'isOrder': 'true'
        });
      }
    }

    Navigator.pop(context);
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final allAddresses = [...savedAddresses, ...orderAddresses];
          // Aynı adresi birden fazla göstermemek için
          final uniqueAddresses = [];
          final seen = <String>{};
          for (var a in allAddresses) {
            if (!seen.contains(a['address']) && !deletedOrderAddresses.contains(a['address'])) {
              seen.add(a['address']!);
              uniqueAddresses.add(a);
            }
          }

          return Container(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
            height: MediaQuery.of(context).size.height * 0.85,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Adreslerim", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    IconButton(
                      onPressed: () {
                         _showAddAddressModal(ctx, () {
                            setModalState(() {});
                         });
                      }, 
                      icon: const Icon(Icons.add_circle_outline, color: Color(0xFFD19C97), size: 30)
                    )
                  ],
                ),
                const Divider(height: 30),
                Expanded(
                  child: uniqueAddresses.isEmpty
                    ? const Center(child: Text("Kayıtlı adres bulunamadı.", style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        itemCount: uniqueAddresses.length,
                        itemBuilder: (context, index) {
                          final addr = uniqueAddresses[index];
                          final isOrder = addr['isOrder'] == 'true';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey[200]!)
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(Icons.location_on, color: Color(0xFFD19C97)),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(addr['title'] ?? 'Ev', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                      const SizedBox(height: 5),
                                      Text(addr['address'] ?? '', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                                  onPressed: () {
                                    if (isOrder) {
                                      deletedOrderAddresses.add(addr['address']!);
                                    } else {
                                      savedAddresses.removeWhere((a) => a['address'] == addr['address']);
                                    }
                                    setModalState(() {});
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Adres silindi.")));
                                  },
                                )
                              ],
                            ),
                          );
                        },
                      ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  void _showAddAddressModal(BuildContext parentContext, VoidCallback onAdded) {
    final titleController = TextEditingController();
    final addressController = TextEditingController();

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Yeni Adres Ekle", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 15),
            _buildProfileField("Adres Başlığı (Örn: Ev, İş)", titleController),
            const SizedBox(height: 15),
            _buildProfileField("Açık Adres", addressController, maxLines: 3),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD19C97),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                ),
                onPressed: () {
                  if (titleController.text.isEmpty || addressController.text.isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text("Lütfen tüm alanları doldurun.")));
                    return;
                  }
                  
                  savedAddresses.insert(0, {
                    'title': titleController.text,
                    'address': addressController.text,
                    'isOrder': 'false'
                  });
                  
                  Navigator.pop(ctx);
                  onAdded();
                  ScaffoldMessenger.of(parentContext).showSnackBar(const SnackBar(content: Text("Adres başarıyla eklendi."), backgroundColor: Colors.green));
                },
                child: const Text("Adresi Kaydet", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'teslim edildi': return Colors.green;
      case 'iptal edildi': return Colors.red;
      case 'yolda': return Colors.blue;
      default: return Colors.orange;
    }
  }

  Widget _buildLoginRequired() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.account_circle_outlined, size: 80, color: Colors.grey),
            const SizedBox(height: 20),
            const Text("Hesabınızı yönetmek için giriş yapın"),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD19C97)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen())).then((_) => setState(() {})),
              child: const Text("Hemen Giriş Yap", style: TextStyle(color: Colors.black)),
            )
          ],
        ),
      ),
    );
  }

  void _showFAQ(BuildContext context) {
    final List<Map<String, String>> faqs = [
      {"q": "Siparişimi ne zaman teslim alabilirim?", "a": "Siparişleriniz 1-3 iş günü içinde kargoya teslim edilmektedir."},
      {"q": "Kargo ücreti ne kadar?", "a": "500 TL ve üzeri alışverişlerde kargo ücretsizdir. 500 TL altındaki siparişlerde sabit ücret uygulanır."},
      {"q": "İade süreci nasıl işliyor?", "a": "Siparişinizi teslim aldıktan sonra 14 gün içinde iade talebinde bulunabilirsiniz."},
      {"q": "Ürünleriniz orijinal mi?", "a": "Evet, tüm ürünlerimiz %100 orijinal ve garanti kapsamındadır."},
    ];
    _showExpansionModal(context, "Sık Sorulan Sorular", faqs);
  }

  void _showTerms(BuildContext context) {
    final List<Map<String, String>> terms = [
      {"q": "Mesafeli Satış Sözleşmesi", "a": "Bu sözleşme, Modern Mağaza ile Müşteri arasında elektronik ortamda kurulmuştur. Konusu, ürünlerin satışı ve teslimine ilişkin hak ve yükümlülüklerin belirlenmesidir."},
      {"q": "Ön Bilgilendirme Formu", "a": "Siparişinizi onaylamadan önce ürünün temel nitelikleri, fiyatı ve teslimat bilgileri hakkında bilgilendirilmeniz esastır. Bu form, bu bilgileri içermektedir."},
    ];
    _showExpansionModal(context, "Şartlar ve Koşullar", terms);
  }

  void _showPrivacy(BuildContext context) {
    final List<Map<String, String>> privacy = [
      {"q": "KVKK Aydınlatma Metni", "a": "6698 sayılı KVKK kapsamında kişisel verileriniz hukuka uygun olarak işlenmektedir. Verilerinizin işlenip işlenmediğini öğrenme ve düzeltme isteme hakkınız vardır."},
      {"q": "Gizlilik Politikası", "a": "Müşteri verileri en üst düzey güvenlik standartları ile korunmaktadır. Paylaştığınız bilgiler sadece sipariş ve iletişim süreçlerinde kullanılır."},
      {"q": "Çerez Politikası", "a": "Sitemizde kullanıcı deneyimini artırmak için çerezler kullanılmaktadır. Çerezleri tarayıcı ayarlarınızdan yönetebilirsiniz."},
      {"q": "İade ve Değişim Politikası", "a": "Ürünleri teslim tarihinden itibaren 14 gün içinde kullanılmamış ve orijinal ambalajında olmak kaydıyla iade edebilirsiniz."},
    ];
    _showExpansionModal(context, "Yasal ve Gizlilik", privacy);
  }

  void _showExpansionModal(BuildContext context, String title, List<Map<String, String>> items) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) => ExpansionTile(
                  title: Text(items[index]["q"]!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(items[index]["a"]!, style: const TextStyle(color: Colors.black54, height: 1.5)),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAppRatingModal(BuildContext context) {
    int selectedRating = 0;
    final reviewController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Değerlendir", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                "Modern Mağaza deneyiminizi nasıl buldunuz?",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    iconSize: 40,
                    icon: Icon(
                      index < selectedRating ? Icons.star : Icons.star_border,
                      color: const Color(0xFFD19C97),
                    ),
                    onPressed: () {
                      setModalState(() {
                        selectedRating = index + 1;
                      });
                    },
                  );
                }),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: reviewController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Görüşlerinizi bizimle paylaşın (İsteğe bağlı)",
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey[300]!)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey[200]!)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFD19C97))),
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD19C97),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    if (selectedRating == 0) {
                      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text("Lütfen bir yıldız derecelendirmesi seçin.")));
                      return;
                    }
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text("Değerlendirmeniz için teşekkür ederiz!"),
                      backgroundColor: Colors.green,
                    ));
                  },
                  child: const Text("Gönder", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showDialogText(BuildContext context, String title, String content) {
    showDialog(context: context, builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Kapat"))],
    ));
  }
}
