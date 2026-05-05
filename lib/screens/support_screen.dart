import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_manager.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Eğer kullanıcı giriş yapmışsa bilgileri otomatik doldur
    if (AuthManager().isLoggedIn) {
      _nameController.text = AuthManager().userName ?? "";
      // E-posta bilgisini de API'den veya AuthManager'dan çekebiliriz
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success = await ApiService().createSupportRequest(
      _nameController.text,
      _emailController.text,
      _subjectController.text,
      _messageController.text,
    );

    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Destek talebiniz başarıyla iletildi. En kısa sürede dönüş yapacağız."),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Talep gönderilirken bir hata oluştu. Lütfen tekrar deneyin."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFD19C97); // Web sitesindeki buton rengi

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Destek"),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Bölümü (Web'deki gibi)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              color: Colors.grey[50],
              child: Column(
                children: [
                  const Text(
                    "DESTEK İÇİN MESAJ GÖNDERİN",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Ana Sayfa", style: TextStyle(color: primaryColor.withOpacity(0.7), fontSize: 13)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text("-", style: TextStyle(color: Colors.grey)),
                      ),
                      const Text("Destek", style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text(
                      "—— Destek İçin İletişime Geçin ——",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black54),
                    ),
                    const SizedBox(height: 30),
                    
                    _buildTextField(
                      controller: _nameController,
                      hintText: "Adınız",
                      validator: (value) => value == null || value.isEmpty ? "Lütfen adınızı girin" : null,
                    ),
                    const SizedBox(height: 15),
                    
                    _buildTextField(
                      controller: _emailController,
                      hintText: "Email Adresiniz",
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Lütfen email adresinizi girin";
                        if (!value.contains("@")) return "Geçerli bir email adresi girin";
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    
                    _buildTextField(
                      controller: _subjectController,
                      hintText: "Konu",
                      validator: (value) => value == null || value.isEmpty ? "Lütfen bir konu belirtin" : null,
                    ),
                    const SizedBox(height: 15),
                    
                    _buildTextField(
                      controller: _messageController,
                      hintText: "Destek İstediğiniz Konuyu Açıklayın",
                      maxLines: 6,
                      validator: (value) => value == null || value.isEmpty ? "Lütfen mesajınızı yazın" : null,
                    ),
                    const SizedBox(height: 30),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          elevation: 0,
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero), // Web'deki gibi keskin köşeler
                        ),
                        onPressed: _isLoading ? null : _submitForm,
                        child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Destek Talebi Oluştur",
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: Color(0xFFD19C97)),
        ),
      ),
    );
  }
}
