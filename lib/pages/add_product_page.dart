
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/product_service.dart';

const Color hijau = Color(0xFF315C46);
const Color latar = Color(0xFFF7F8F5);

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final namaController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();
  final deskripsiController = TextEditingController();

  Uint8List? imageBytes;
  String? imageName;
  int? selectedCategoryId;

  bool isLoading = false;
  late Future<List<dynamic>> categoriesFuture;

  @override
  void initState() {
    super.initState();
    categoriesFuture = ProductService.getCategories();
  }

  Future<void> pilihGambar() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();

      setState(() {
        imageBytes = bytes;
        imageName = image.name;
      });
    }
  }

  Future<void> simpanProduk() async {
    if (namaController.text.trim().isEmpty ||
        selectedCategoryId == null ||
        hargaController.text.isEmpty ||
        stokController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data produk wajib diisi')),
      );
      return;
    }

    final harga = double.tryParse(hargaController.text);
    final stok = int.tryParse(stokController.text);

    if (harga == null || stok == null || harga < 0 || stok < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga dan stok harus berupa angka yang valid'),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      String gambar = '';

      if (imageBytes != null) {
        gambar = await ProductService.uploadImage(
          imageBytes!,
          imageName ?? 'produk.jpg',
        );
      }

      final result = await ProductService.addProduct({
        'nama': namaController.text.trim(),
        'category_id': selectedCategoryId,
        'harga': harga,
        'stok': stok,
        'deskripsi': deskripsiController.text.trim(),
        'gambar': gambar,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Produk berhasil ditambahkan',
          ),
          backgroundColor: hijau,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambahkan produk: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  InputDecoration dekorasi(
    String label,
    IconData ikon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(ikon, color: hijau),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E5E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E5E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: hijau, width: 1.5),
      ),
    );
  }

  Widget judulBagian(String judul, String keterangan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF26372D),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          keterangan,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget field(
    String label,
    IconData ikon,
    TextEditingController controller, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: dekorasi(label, ikon),
    );
  }

  Widget uploadGambar() {
    return GestureDetector(
      onTap: pilihGambar,
      child: Container(
        height: 190,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4F0),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hijau.withOpacity(0.4),
            width: 1.3,
          ),
        ),
        child: imageBytes == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 48,
                    color: hijau,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Pilih Gambar Produk',
                    style: TextStyle(
                      color: hijau,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Ketuk untuk mengambil gambar dari galeri',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Gambar bersifat opsional',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      imageBytes!,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: IconButton(
                        onPressed: () {
                          setState(() {
                            imageBytes = null;
                            imageName = null;
                          });
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                        ),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    hargaController.dispose();
    stokController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Tambah Produk',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            judulBagian(
              'Foto Produk',
              'Tambahkan foto agar produk lebih mudah dikenali',
            ),
            const SizedBox(height: 12),
            uploadGambar(),

            const SizedBox(height: 25),

            judulBagian(
              'Informasi Produk',
              'Lengkapi informasi produk yang ingin ditambahkan',
            ),
            const SizedBox(height: 15),

            field(
              'Nama Produk',
              Icons.shopping_bag_outlined,
              namaController,
            ),

            const SizedBox(height: 15),

            FutureBuilder<List<dynamic>>(
              future: categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: hijau),
                  );
                }

                if (snapshot.hasError) {
                  return Column(
                    children: [
                      const Text('Gagal mengambil kategori'),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            categoriesFuture =
                                ProductService.getCategories();
                          });
                        },
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  );
                }

                final categories = snapshot.data ?? [];

                if (categories.isEmpty) {
                  return const Text('Belum ada kategori');
                }

                return DropdownButtonFormField<int>(
                  value: selectedCategoryId,
                  decoration: dekorasi(
                    'Pilih Kategori',
                    Icons.category_outlined,
                  ),
                  items: categories.map((category) {
                    return DropdownMenuItem<int>(
                      value: int.parse(category['id'].toString()),
                      child: Text(
                        category['nama_kategori'].toString(),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategoryId = value;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 15),

            field(
              'Harga Produk',
              Icons.payments_outlined,
              hargaController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),

            const SizedBox(height: 15),

            field(
              'Stok Produk',
              Icons.inventory_2_outlined,
              stokController,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 15),

            field(
              'Deskripsi Produk',
              Icons.description_outlined,
              deskripsiController,
              maxLines: 4,
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: isLoading ? null : simpanProduk,
                style: ElevatedButton.styleFrom(
                  backgroundColor: hijau,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 23,
                        width: 23,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.save_outlined),
                          SizedBox(width: 9),
                          Text(
                            'Simpan Produk',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
